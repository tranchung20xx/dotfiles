;;; my-icomplete-highlight.el --- icomplete/fido highlighting  -*- lexical-binding: t; -*-

(require 'subr-x)

(defgroup my-icomplete nil
  "Directory and sole-match highlighting for icomplete/fido."
  :group 'icomplete)

(defface icomplete-dir
  '((t :inherit font-lock-function-name-face))
  "Directory parts of candidates and typed input in icomplete/fido."
  :group 'my-icomplete)

(defface icomplete-determined
  '((t :inherit font-lock-comment-face :weight bold))
  "Sole (bracketed) match in icomplete/fido."
  :group 'my-icomplete)

(defcustom my/icomplete-file-categories '(file project-file)
  "Completion categories whose candidates are file names."
  :type '(repeat symbol)
  :group 'my-icomplete)

(defcustom my/icomplete-buffer-categories '(buffer project-buffer)
  "Completion categories whose candidates are buffer names."
  :type '(repeat symbol)
  :group 'my-icomplete)

(defcustom my/icomplete-highlight-determined t
  "Non-nil means highlight the bracketed sole match."
  :type 'boolean
  :group 'my-icomplete)

(defconst my/icomplete--buf-tag-re "<[^>]+>\\'"
  "Regexp matching buffer uniquification tags like <dir>.")

;;; Category

(defun my/icomplete--category ()
  "Return the completion category of the current minibuffer, or nil.
Computed fresh each time, so it stays correct for recursive minibuffers
and for tables whose category depends on the input."
  (when minibuffer-completion-table
    (completion-metadata-get
     (completion-metadata (minibuffer-contents)
                          minibuffer-completion-table
                          minibuffer-completion-predicate)
     'category)))

(defun my/icomplete--highlighted-category-p (cat)
  "Return non-nil if category CAT should get directory highlighting."
  (or (memq cat my/icomplete-file-categories)
      (memq cat my/icomplete-buffer-categories)))

;;; Minibuffer input: highlight the directory prefix typed so far

(defun my/icomplete--update-overlay (ov)
  "Resize OV to cover the directory prefix of the minibuffer input."
  (when (overlay-buffer ov)             ; skip if already deleted
    (let* ((beg (minibuffer-prompt-end))
           (end (if (my/icomplete--highlighted-category-p
                     (my/icomplete--category))
                    (save-excursion
                      (goto-char (point-max))
                      (if (search-backward "/" beg t)
                          (1+ (point))
                        beg))
                  beg)))
      (unless (and (= (overlay-start ov) beg)
                   (= (overlay-end ov) end))
        (move-overlay ov beg end)))))

(defun my/icomplete--setup ()
  "Install the input-highlighting overlay in this minibuffer session."
  (when minibuffer-completion-table
    (let* ((ov (make-overlay (minibuffer-prompt-end) (minibuffer-prompt-end)
                             nil t t))
           ;; An error in `after-change-functions' makes Emacs reset the
           ;; whole hook to nil, so never let one escape.
           (update (lambda (&rest _)
                     (with-demoted-errors "icomplete highlight: %S"
                       (my/icomplete--update-overlay ov))))
           cleanup)
      (setq cleanup
            (lambda ()
              (delete-overlay ov)
              (remove-hook 'after-change-functions update t)
              (remove-hook 'minibuffer-exit-hook cleanup t)))
      (overlay-put ov 'face 'icomplete-dir)
      (overlay-put ov 'priority 100)
      (add-hook 'after-change-functions update nil t)
      (add-hook 'minibuffer-exit-hook cleanup nil t)
      (funcall update))))

;;; Completion candidates

(defun my/icomplete--highlight-candidate (s pos cand is-buf)
  "Highlight directory part of CAND found at POS in string S.
If IS-BUF is non-nil, also highlight <dir> uniquification tags.
Return position past the candidate, or nil if CAND is not found."
  (when-let* ((m (string-search cand s pos)))
    (let* ((len (length cand))
           (tag-beg (and is-buf (> len 2)
                         (eq (aref cand (1- len)) ?>)
                         (string-match my/icomplete--buf-tag-re cand)
                         (match-beginning 0)))
           (base (if tag-beg (substring cand 0 tag-beg) cand))
           (dir-len (length (or (file-name-directory base) ""))))
      (when (> dir-len 0)
        (add-face-text-property m (+ m dir-len) 'icomplete-dir t s))
      (when tag-beg
        (add-face-text-property (+ m tag-beg) (+ m len) 'icomplete-dir t s))
      (+ m len))))

(defun my/icomplete--annotate (s)
  "Highlight directory parts and the determined match in icomplete output S."
  (when (> (length s) 0)
    (let* ((cat (my/icomplete--category))
           (is-buf (and (memq cat my/icomplete-buffer-categories) t)))
      (when (my/icomplete--highlighted-category-p cat)
        (let ((pos 0)
              (len (length s))
              (comps (completion-all-sorted-completions)))
          (while (and (consp comps) (stringp (car comps)) (< pos len))
            (if-let* ((new-pos (my/icomplete--highlight-candidate
                                s pos (car comps) is-buf)))
                (setq pos new-pos comps (cdr comps))
              (setq comps nil)))))
      (when my/icomplete-highlight-determined
        (let ((ch (aref s 0)))
          (when (memq ch '(?\[ ?\())
            (when-let* ((end (string-search (if (eq ch ?\[) "]" ")") s 1)))
              (add-face-text-property 1 end 'icomplete-determined nil s)))))))
  s)

(defun my/icomplete-dir-annotate (s)
  "Filter-return advice for `icomplete-completions'.
On any error, turn the mode off and return S unchanged, so a bug here
can never leave the minibuffer unusable."
  (condition-case err
      (my/icomplete--annotate s)
    (error
     (my/icomplete-highlight-mode -1)
     (message "my/icomplete-highlight-mode disabled after error: %S" err)
     s)))

;;; Mode

(define-minor-mode my/icomplete-highlight-mode
  "Highlight directories and the sole match in icomplete/fido."
  :global t
  :group 'my-icomplete
  (if my/icomplete-highlight-mode
      (progn
        (add-hook 'minibuffer-setup-hook #'my/icomplete--setup)
        (advice-add 'icomplete-completions :filter-return
                    #'my/icomplete-dir-annotate))
    (remove-hook 'minibuffer-setup-hook #'my/icomplete--setup)
    (advice-remove 'icomplete-completions #'my/icomplete-dir-annotate)))

(provide 'my-icomplete-highlight)
