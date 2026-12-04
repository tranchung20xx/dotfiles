;;; early-init.el --- Early initialization  -*- lexical-binding: t; -*-
;;  Based on: https://github.com/rexim/dotfiles

;;; Startup performance: defer GC and file-name-handler during init

(setq gc-cons-threshold most-positive-fixnum  ; suppress GC at startup
      gc-cons-percentage 1)

(defvar my/file-name-handler-alist-saved file-name-handler-alist)
(setq file-name-handler-alist nil)

(defun my/restore-startup-optimizations ()
  "Restore sane GC and file-name-handler settings after startup."
  (setq gc-cons-percentage 0.1
        file-name-handler-alist my/file-name-handler-alist-saved))

(add-hook 'emacs-startup-hook #'my/restore-startup-optimizations)

;;; Redirect runtime data out of the source tree

(setq user-emacs-directory (expand-file-name "user/" "~/.emacs.d/"))
(setq package-user-dir (expand-file-name "elpa" user-emacs-directory))

(when (boundp 'native-comp-eln-load-path)
  (add-to-list 'native-comp-eln-load-path
               (expand-file-name "eln-cache/" user-emacs-directory)))

;;; Native compilation: silence noisy async warnings

(when (boundp 'native-comp-async-report-warnings-errors)
  (setq native-comp-async-report-warnings-errors 'silent))

;;; UI: suppress chrome as early as possible (before first frame)
(push '(menu-bar-lines . 0)   default-frame-alist)
(push '(tool-bar-lines . 0)   default-frame-alist)
(push '(vertical-scroll-bars) default-frame-alist)
(push '(background-color . "#181818") default-frame-alist)
(push '(foreground-color . "#e4e4ef") default-frame-alist)
(push '(font . "Iosevka 26")          default-frame-alist)

(setq frame-inhibit-implied-resize t   ; avoid a spurious resize at startup
      window-resize-pixelwise t)

;;; Startup misc

(setq inhibit-startup-screen t
      inhibit-compacting-font-caches t
      bidi-inhibit-bpa t)

(when (boundp 'pgtk-wait-for-event-timeout)
  (setq pgtk-wait-for-event-timeout 0.001))

;;; Package manager

(setq custom-file (expand-file-name "~/.emacs.d/custom.el"))

(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)

;; (provide 'early-init)
;;; early-init.el ends here
