;;; -*- lexical-binding: t -*-
(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(auto-revert-avoid-polling t)
 '(auto-revert-verbose nil)
 '(auto-save-list-file-prefix nil)
 '(bidi-paragraph-direction 'left-to-right)
 '(c-basic-offset 4)
 '(c-ts-indent-offset 4)
 '(c-ts-mode-enable-doxygen t)
 '(column-number-mode t)
 '(compilation-always-kill t)
 '(compilation-scroll-output t)
 '(completion-preview-minimum-symbol-length 2)
 '(completion-styles '(flex))
 '(confirm-kill-emacs 'y-or-n-p)
 '(create-lockfiles nil)
 '(delete-by-moving-to-trash t)
 '(delete-selection-mode t)
 '(dired-auto-revert-buffer 'dired-directory-changed-p)
 '(dired-clean-confirm-killing-deleted-buffers nil)
 '(dired-copy-dereference t)
 '(dired-do-revert-buffer 'dired-directory-changed-p)
 '(dired-dwim-target t)
 '(dired-listing-switches "-alhv" nil nil "Customized with use-package dired")
 '(dired-omit-files "\\`[.]?#\\|\\`[.][.]?\\'\\|^\\..+$")
 '(dired-recursive-copies 'always)
 '(disabled-command-function 'ignore t)
 '(display-line-numbers-type 'relative)
 '(duplicate-line-final-position -1)
 '(fido-mode t)
 '(gc-cons-percentage 0.1)
 '(gc-cons-threshold (* 32 1024 1024))
 '(global-auto-revert-mode t)
 '(global-auto-revert-non-file-buffers t)
 '(global-display-line-numbers-mode t)
 '(global-so-long-mode t)
 '(grep-find-command '("rg -uu --no-heading --color=never -nSe ''" . 41))
 '(icomplete-compute-delay 0.03)
 '(ignored-local-variable-values '((eval when (fboundp 'rainbow-mode) (rainbow-mode 1))))
 '(indent-tabs-mode nil)
 '(make-backup-files nil)
 '(package-selected-packages
   '(cape cmake-mode d-mode devdocs dired-subtree dtrt-indent go-mode
          groovy-mode gtags-mode json-mode magit markdown-mode
          meson-mode minuet move-text multiple-cursors ninja-mode
          paredit qml-mode rust-mode typescript-mode yaml-mode
          yasnippet))
 '(prog-mode-hook '(whitespace-mode))
 '(ring-bell-function 'ignore)
 '(safe-local-variable-directories '("/home/chung/Programming/rmk/" "~/Programming/"))
 '(savehist-mode t)
 '(show-paren-mode t)
 '(tab-width 4)
 '(text-mode-hook '(whitespace-mode text-mode-hook-identify))
 '(treesit-enabled-modes t)
 '(use-package-always-ensure t)
 '(use-short-answers t)
 '(warning-suppress-types '((files)))
 '(whitespace-style
   '(face trailing tabs spaces newline empty indentation space-after-tab
          space-before-tab space-mark tab-mark)))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )
