;;; init.el --- Main initialization  -*- lexical-binding: t; -*-
;;  Based on: https://github.com/rexim/dotfiles

;;; Core Emacs settings

(use-package emacs
  :ensure nil
  :hook
  (before-save . delete-trailing-whitespace)
  :config
  (load custom-file 'noerror 'nomessage))

;;; Completion

(use-package icomplete
  :hook (after-init . fido-mode))

(use-package corfu
  :init
  (global-corfu-mode)
  (corfu-popupinfo-mode)
  :custom
  (corfu-auto t)
  :config
  ;; Reduce the corfu annoying that i dont want to fight with
  (setq corfu-map (make-sparse-keymap))
  (define-key corfu-map (kbd "C-n") #'corfu-next)
  (define-key corfu-map (kbd "C-p") #'corfu-previous)
  (define-key corfu-map (kbd "RET") #'corfu-insert))

;; Completion-at-point extensions
(use-package cape
  :init
  (add-hook 'completion-at-point-functions #'cape-file)
  (add-hook 'completion-at-point-functions #'cape-dabbrev)
  (add-hook 'completion-at-point-functions #'cape-keyword))

;;; Snippets

(use-package yasnippet
  :hook (after-init . yas-global-mode)
  :custom
  (yas-snippet-dirs `(,(expand-file-name "~/.emacs.d/snippets"))))

;;; Build / Compilation

(use-package compile
  :bind ("C-x p r" . recompile)
  :config
  ;; Match: file(line,col) [Warning:]
  (add-to-list 'compilation-error-regexp-alist
               '("\\([^()\n]+\\)(\\([0-9]+\\)\\(,\\([0-9]+\\)\\)?) \\(Warning:\\)?" 1 2 (4) (5))))

(use-package xterm-color
  :config
  (add-to-list 'compilation-environment "TERM=xterm-256color")
  (defun my/compilation-filter-xterm-color (orig proc string)
    (funcall orig proc (xterm-color-filter string)))
  (advice-add 'compilation-filter :around #'my/compilation-filter-xterm-color))

;;; Version control

(use-package transient)
(use-package magit)

;;; File and directory navigation

(use-package dired-subtree
  :after dired
  :bind (:map dired-mode-map
              ("<tab>"     . dired-subtree-insert)
              ("<backtab>" . dired-subtree-remove)))

;;; Editing enhancements

(use-package move-text
  :bind (("M-p" . move-text-up)
         ("M-n" . move-text-down)))

(use-package multiple-cursors
  :bind (("C-S-c C-S-c" . mc/edit-lines)
         ("C->"         . mc/mark-next-like-this)
         ("C-<"         . mc/mark-previous-like-this)
         ("C-c C-<"     . mc/mark-all-like-this)
         ("C-\""        . mc/skip-to-next-like-this)
         ("C-:"         . mc/skip-to-previous-like-this)))

(use-package paredit
  :hook ((emacs-lisp-mode
          lisp-mode
          common-lisp-mode
          clojure-mode
          scheme-mode
          racket-mode)
         . paredit-mode))

;;; Code navigation / indexing

(use-package gtags-mode
  :custom (gtags-mode-lighter " gtags")
  :hook (prog-mode . gtags-mode)
  :init
  (setenv "GTAGSLABEL" "native-pygments")
  (setenv "GTAGSCONF" "/etc/gtags.conf"))

;;; Indentation

(use-package dtrt-indent
  :custom (dtrt-indent-lighter "")
  :hook (after-init . dtrt-indent-global-mode))

(use-package editorconfig
  :config (editorconfig-mode 1))

;;; Language modes

(use-package d-mode)
;; (use-package go-mode)
;; (use-package lua-mode)
(use-package qml-mode)
;; (use-package yaml-mode)
;; (use-package json-mode)
;; (use-package rust-mode)
(use-package cmake-mode)
(use-package meson-mode)
(use-package ninja-mode)
;; (use-package groovy-mode)
(use-package markdown-mode)
;; (use-package typescript-mode)

;;; Documentation

(use-package devdocs)

;;; Local packages (misc/)

(when (file-directory-p "~/.emacs.d/misc")
  ;; Theme
  (use-package gruber-darker-theme
    :load-path "~/.emacs.d/misc"
    :config
    (load-theme 'gruber-darker t))

  ;; Personal utilities and keybindings
  (use-package my-misc
    :load-path "~/.emacs.d/misc")

  ;; Enhanced icomplete/fido highlighting
  (use-package my-icomplete-highlight
    :load-path "~/.emacs.d/misc"
    :after icomplete
    :config
    (my/icomplete-highlight-mode 1)))

(use-package minuet
  :bind
  (("M-i" . #'minuet-show-suggestion)
   ("C-c m" . #'minuet-configure-provider)
   :map minuet-active-mode-map
   ("M-A" . #'minuet-accept-suggestion)
   ("<tab>" . #'minuet-accept-suggestion-line)
   ("M-n" . #'minuet-next-suggestion)
   ("M-p" . #'minuet-previous-suggestion)
   ("C-g" . #'minuet-dismiss-suggestion))
  :custom
  (minuet-n-completions 1)
  (minuet-context-window 1024)
  :config
  (plist-put minuet-openai-fim-compatible-options :end-point "http://localhost:8012/v1/completions")
  ;; For Windows users, TERM may not be present in environment variables.
  ;; Consider using APPDATA instead.
  (plist-put minuet-openai-fim-compatible-options :name "Llama.cpp")
  (plist-put minuet-openai-fim-compatible-options :api-key "TERM")
  (plist-put minuet-openai-fim-compatible-options :model "PLACEHOLDER")

  (minuet-set-nested-plist minuet-openai-fim-compatible-options nil :template :suffix)
  (minuet-set-optional-options
   minuet-openai-fim-compatible-options
   :prompt
   (defun minuet-llama-cpp-fim-qwen-prompt-function (ctx)
     (format "<|fim_prefix|>%s\n%s<|fim_suffix|>%s<|fim_middle|>"
             (plist-get ctx :language-and-tab)
             (plist-get ctx :before-cursor)
             (plist-get ctx :after-cursor)))
   :template))

(provide 'init)
;;; init.el ends here
