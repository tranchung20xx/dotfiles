;;; init.el --- Main initialization  -*- lexical-binding: t; -*-
;;  Based on: https://github.com/rexim/dotfiles

;;; Core Emacs settings

(use-package emacs
  :ensure nil
  :hook
  (before-save . delete-trailing-whitespace)
  :config
  ;; Load Custom variables last so they can override use-package defaults
  (load custom-file 'noerror 'nomessage))

;;; Completion

(use-package icomplete
  :ensure nil
  :defer t)

;; In-buffer completion preview (Emacs 30+)
(use-package completion-preview
  :ensure nil
  :defer t
  :hook (after-init . global-completion-preview-mode)
  :bind (:map completion-preview-active-mode-map
              ("C-n" . completion-preview-next-candidate)
              ("C-p" . completion-preview-prev-candidate)
              ("RET" . completion-preview-insert)))

;; Completion-at-point extensions
(use-package cape
  :defer t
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
  :ensure nil
  :bind ("M-C-g" . recompile)
  :config
  ;; Match: file(line,col) [Warning:]
  (add-to-list 'compilation-error-regexp-alist
               '("\\([^()\n]+\\)(\\([0-9]+\\)\\(,\\([0-9]+\\)\\)?) \\(Warning:\\)?" 1 2 (4) (5))))

;;; Version control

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

;;; File and directory navigation

(use-package dired-subtree
  :after dired
  :bind (:map dired-mode-map
              ("<tab>"     . dired-subtree-insert)
              ("<backtab>" . dired-subtree-remove)))

;;; Editing enhancements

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
  :hook ((emacs-lisp-mode
          lisp-mode
          common-lisp-mode
          clojure-mode
          scheme-mode
          racket-mode)
         . paredit-mode))

;;; Code navigation / indexing

(use-package gtags-mode
  :defer t
  :custom (gtags-mode-lighter " gtags")
  :hook (prog-mode . gtags-mode)
  :init
  (setenv "GTAGSLABEL" "native-pygments")
  (setenv "GTAGSCONF" "/etc/gtags.conf"))

;;; Indentation

(use-package dtrt-indent
  :defer t
  :custom
  (dtrt-indent-lighter "")
  (dtrt-indent-global-mode t))

(use-package editorconfig
  :ensure nil
  :config (editorconfig-mode 1))

;;; Language modes (all deferred — loaded only when needed)

(use-package d-mode          :defer t)
;; (use-package go-mode         :defer t)
;; (use-package lua-mode        :defer t)
(use-package qml-mode        :defer t)
;; (use-package yaml-mode       :defer t)
;; (use-package json-mode       :defer t)
;; (use-package rust-mode       :defer t)
(use-package cmake-mode      :defer t)
(use-package meson-mode      :defer t)
(use-package ninja-mode      :defer t)
;; (use-package groovy-mode     :defer t)
(use-package markdown-mode   :defer t)
;; (use-package typescript-mode :defer t)

;;; Shell / terminal integration (ghostel)

(use-package ghostel
  :defer t
  :custom
  (ghostel-compile-global-mode t)
  (ghostel-shell-command-global-mode t)
  (ghostel-compile-global-mode-excluded-modes nil))

;;; Documentation

(use-package devdocs :defer t)

;;; Local packages (misc/)

(when (file-directory-p "~/.emacs.d/misc")
  ;; Theme
  (use-package gruber-darker-theme
    :ensure nil
    :load-path "~/.emacs.d/misc"
    :config
    (load-theme 'gruber-darker t))

  ;; Personal utilities and keybindings
  (use-package my-misc
    :ensure nil
    :load-path "~/.emacs.d/misc")

  ;; Enhanced icomplete/fido highlighting
  (use-package my-icomplete-highlight
    :ensure nil
    :load-path "~/.emacs.d/misc"
    :after icomplete
    :config
    (my/icomplete-highlight-mode 1)))

(use-package minuet
  :bind
  (;; Trigger completions manually
   ("M-i" . #'minuet-show-suggestion)
   ("M-y" . #'minuet-complete-with-minibuffer)
   ("C-c m" . #'minuet-configure-provider)
   ;; Active only while a suggestion overlay is shown
   :map minuet-active-mode-map
   ("M-A" . #'minuet-accept-suggestion)
   ("<tab>" . #'minuet-accept-suggestion-line)
   ("M-n" . #'minuet-next-suggestion)
   ("M-p" . #'minuet-previous-suggestion)
   ("C-g" . #'minuet-dismiss-suggestion))
  :config
  (setq minuet-provider 'openai-fim-compatible)
  (setq minuet-n-completions 1) ; recommended for Local LLM for resource saving
  ;; I recommend beginning with a small context window size and incrementally
  ;; expanding it, depending on your local computing power. A context window
  ;; of 512, serves as an good starting point to estimate your computing
  ;; power. Once you have a reliable estimate of your local computing power,
  ;; you should adjust the context window to a larger value.
  (setq minuet-context-window 512)
  (plist-put minuet-openai-fim-compatible-options :end-point "http://localhost:8012/v1/completions")
  ;; an arbitrary non-null environment variable as placeholder
  ;; For Windows users, TERM may not be present in environment variables.
  ;; Consider using APPDATA instead.
  (plist-put minuet-openai-fim-compatible-options :name "Llama.cpp")
  (plist-put minuet-openai-fim-compatible-options :api-key "TERM")
  ;; The model is set by the llama-cpp server and cannot be altered
  ;; post-launch.
  (plist-put minuet-openai-fim-compatible-options :model "PLACEHOLDER")

  ;; Llama.cpp does not support the `suffix` option in FIM completion.
  ;; Therefore, we must disable it and manually populate the special
  ;; tokens required for FIM completion.
  (minuet-set-nested-plist minuet-openai-fim-compatible-options nil :template :suffix)
  (minuet-set-optional-options
   minuet-openai-fim-compatible-options
   :prompt
   (defun minuet-llama-cpp-fim-qwen-prompt-function (ctx)
     (format "<|fim_prefix|>%s\n%s<|fim_suffix|>%s<|fim_middle|>"
             (plist-get ctx :language-and-tab)
             (plist-get ctx :before-cursor)
             (plist-get ctx :after-cursor)))
   :template)

  (minuet-set-optional-options minuet-openai-fim-compatible-options :max_tokens 56))

(provide 'init)
;;; init.el ends here
