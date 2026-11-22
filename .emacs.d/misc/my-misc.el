;;; my-misc.el --- Personal keybindings and utilities  -*- lexical-binding: t; -*-

(keymap-global-unset "C-x p") ;; Fck project.el
(keymap-global-unset "C-x C-z")
(keymap-global-unset "C-z")
;; (keymap-global-set "C-x p g" #'grep)
(keymap-global-set "C-x C-d" #'find-file) ;; We have C-x d, you know
(keymap-global-set "C-x C-g" #'ffap)
(keymap-global-set "C-x p g" #'grep-find)
(keymap-global-set "C-x p f" #'my/fd-find-file)

(keymap-global-set "C-," #'duplicate-dwim)
(keymap-global-set "M-u" #'upcase-dwim)
(keymap-global-set "M-l" #'downcase-dwim)
(keymap-global-set "M-c" #'capitalize-dwim)

;; Add / to dired buffer name
(add-hook 'dired-mode-hook
          (lambda ()
            (unless (string-suffix-p "/" (buffer-name))
              (rename-buffer (concat (buffer-name) "/") t))))

(defun my/smart-electric-indent (_)
  (let ((ppss (syntax-ppss)))
    (when (or (nth 3 ppss)
              (nth 4 ppss))
      'no-indent)))
(add-hook 'electric-indent-functions #'my/smart-electric-indent)

(defun my/fd-find-file ()
  "Find a file beneath `default-directory' using fd."
  (interactive)
  (unless (executable-find "fd")
    (user-error "fd not found on PATH"))
  (let* ((files (let ((gc-cons-threshold most-positive-fixnum))
                  (process-lines "fd" "--type" "f" "--unrestricted"
                                 "--exclude" ".git" "--color=never"
                                 "--strip-cwd-prefix"
                                 "--threads" (number-to-string
                                              (max 4 (num-processors))))))
         (table (lambda (string pred action)
                  (if (eq action 'metadata)
                      '(metadata (category . file)
                                 (display-sort-function . identity)
                                 (cycle-sort-function . identity))
                    (complete-with-action action files string pred))))
         (choice (completing-read
                  (format "Find file in %s: " default-directory)
                  table nil t)))
    (unless (string-empty-p choice)
      (find-file (expand-file-name choice default-directory)))))

(provide 'my-misc)
;;; my-misc.el ends here
