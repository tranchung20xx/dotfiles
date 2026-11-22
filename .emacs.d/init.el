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
  (before-save . delete-trailing-whitespace))

(use-package compile
  :ensure nil
  :bind ("M-C-g" . recompile)
  :config
  (add-to-list 'compilation-error-regexp-alist
               '("\\([^()\n]+\\)(\\([0-9]+\\)\\(,\\([0-9]+\\)\\)?) \\(Warning:\\)?" 1 2 (4) (5))))

(use-package icomplete
  :ensure nil)

(when (file-directory-p "~/.emacs.d/misc")
  (use-package my-misc
    :ensure nil
    :load-path "~/.emacs.d/misc")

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

(use-package cape
  :defer t
  :hook ((completion-at-point-functions . cape-file)
         (completion-at-point-functions . cape-dabbrev)
         (eglot-managed-mode . my/eglot-capf-setup))
  :config
  (defun my/eglot-capf-setup ()
    (setq-local completion-at-point-functions
                (list (cape-capf-super
                       #'eglot-completion-at-point
                       #'cape-dabbrev
                       #'cape-keyword)
                      #'cape-file))))


(use-package completion-preview
  :ensure nil
  :hook (after-init . global-completion-preview-mode)
  :bind (:map completion-preview-active-mode-map
         ("C-n" . completion-preview-next-candidate)
         ("C-p" . completion-preview-prev-candidate)
         ("RET" . completion-preview-insert)
         ("M-f" . completion-preview-insert-word)))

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
  (bind-key "<tab>" #'dired-subtree-insert dired-mode-map)
  (bind-key "<backtab>" #'dired-subtree-remove dired-mode-map))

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
  :custom
  (ghostel-compile-global-mode t)
  (ghostel-compile-global-mode-excluded-modes nil))

(use-package devdocs
  :defer t)

(provide 'init)
;;; init.el ends here
