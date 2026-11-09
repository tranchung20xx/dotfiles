;;; init.el --- Main initialization  -*- lexical-binding: t; -*-
;;  This config based-on Tsoding emacs config
;;  https://github.com/rexim/dotfiles

(setq native-comp-async-report-warnings-errors 'silent
        native-comp-compiler-options '("-O2" "-mtune=znver4" "-march=znver4" "-g0" "-fno-omit-frame-pointer")
        native-comp-driver-options   '("-Wl,-z,pack-relative-relocs" "-Wl,-O2" "-Wl,--as-needed")
        package-native-compile t)

(use-package emacs
  :ensure nil
  :config
  (load custom-file 'noerror 'nomessage)

  :hook
  (before-save . delete-trailing-whitespace)
  (emacs-startup . (lambda ()
                     (setq gc-cons-threshold (* 128 1024 1024) ; 128MB — avoids GC during Magit diffs
                           gc-cons-percentage 0.1
                           file-name-handler-alist (delete-dups (append file-name-handler-alist sane--file-name-handler-alist))))))

(use-package compile
  :ensure nil
  :bind ("M-C-g" . recompile)
  :config
  (add-to-list 'compilation-error-regexp-alist
               '("\\([^()\n]+\\)(\\([0-9]+\\)\\(,\\([0-9]+\\)\\)?) \\(Warning:\\)?" 1 2 (4) (5))))

(use-package icomplete
  :ensure nil
  :hook (after-init . fido-mode))

(when (file-directory-p "~/.emacs.d/misc")
  (use-package gruber-darker-theme
    :ensure nil
    :load-path "~/.emacs.d/misc"
    :config
    (load-theme 'gruber-darker t))

  (use-package my-icomplete-highlight
    :ensure nil
    :load-path "~/.emacs.d/misc"
    :after icomplete
    :config
    (my/icomplete-highlight-mode 1)))

(use-package move-text
  :defer t
  :bind (("M-p" . move-text-up)
         ("M-n" . move-text-down)))

(use-package multiple-cursors
  :defer t
  :bind (("C-S-c C-S-c" . mc/edit-lines)
         ("C->"         . mc/mark-next-like-this)
         ("C-<"         . mc/mark-previous-like-this)
         ("C-c C-<"     . mc/mark-all-like-this)
         ("C-\""        . mc/skip-to-next-like-this)
         ("C-:"         . mc/skip-to-previous-like-this)))

(use-package paredit
  :defer t
  :hook ((emacs-lisp-mode lisp-mode common-lisp-mode clojure-mode scheme-mode racket-mode)
         . paredit-mode))

(use-package company
  :hook (after-init . global-company-mode)
  :custom
  (company-idle-delay 0.3)          ; don't trigger on every keystroke
  (company-minimum-prefix-length 2) ; wait for at least 2 chars
  (company-dabbrev-downcase nil)    ; skip expensive case folding
  (company-dabbrev-ignore-case t)
  :config
  ;; Disable company in Magit buffers — it causes significant lag
  (add-hook 'magit-mode-hook (lambda () (company-mode -1))))

(use-package company-shell
  :after company
  :config
  (add-to-list 'company-backends '(company-shell company-shell-env company-fish-shell)))

(use-package yasnippet
  :hook (after-init . yas-global-mode)
  :custom
  (yas-snippet-dirs `(,(expand-file-name "~/.emacs.d/snippets"))))

(use-package transient :defer t)
(use-package magit
  :defer t
  :custom
  (magit-diff-refine-hunk 'all)
  (magit-auto-revert-mode nil)
  (magit-refresh-status-buffer nil)
  (magit-status-show-hashes-in-headers nil)
  (magit-diff-paint-whitespace nil)
  :config
  (add-hook 'magit-diff-mode-hook
            (lambda ()
              (setq-local font-lock-maximum-decoration 1))))

(use-package editorconfig
  :ensure nil
  :config (editorconfig-mode 1))

(use-package gtags-mode
  :defer t
  :custom (gtags-mode-lighter " gtags")
  :hook (prog-mode . gtags-mode)
  :init
  (setenv "GTAGSLABEL" "native-pygments")
  (setenv "GTAGSCONF" "/etc/gtags.conf"))

(use-package dtrt-indent
  :defer t
  :custom
  (dtrt-indent-lighter "")
  (dtrt-indent-global-mode t))

(use-package dired-subtree
  :ensure t
  :after dired
  :config
  (bind-key "<tab>" #'dired-subtree-toggle dired-mode-map)
  (bind-key "<backtab>" #'dired-subtree-cycle dired-mode-map)
  ;; (define-key dired-mode-map (kbd "i") #'dired-subtree-insert)
  ;; (define-key dired-mode-map (kbd ";") #'dired-subtree-remove)
)

(use-package d-mode          :defer t)
(use-package go-mode         :defer t)
(use-package lua-mode        :defer t)
(use-package qml-mode        :defer t)
(use-package yaml-mode       :defer t)
(use-package json-mode       :defer t)
(use-package rust-mode       :defer t)
(use-package cmake-mode      :defer t)
(use-package meson-mode      :defer t)
(use-package ninja-mode      :defer t)
(use-package groovy-mode     :defer t)
(use-package markdown-mode   :defer t)
(use-package typescript-mode :defer t)

(use-package ghostel
  :defer t
  :hook (after-init . ghostel-compile-global-mode)
  :custom
  (ghostel-compile-global-mode-excluded-modes nil))

(when (file-directory-p "~/.emacs.d/misc")
  (use-package my-misc
    :ensure nil
    :load-path "~/.emacs.d/misc"))

(provide 'init)
;;; init.el ends here
