;;; init.el --- Entry point; loads modules in order. -*- lexical-binding: t; -*-

;; This file only wires things together.  Behaviour lives in lisp/*.el,
;; one file per concern, so each piece stays small and easy to disable.
;;
;;   core.el      encoding, files, backups, persistence
;;   ui.el        theme, fonts, window chrome
;;   editing.el   editing behaviour, key hints
;;   writing.el   markdown writing, CJK typesetting
;;   packages.el  third-party packages (loaded last, after the theme)

;; Make lisp/ modules loadable with `require'.
(add-to-list 'load-path (expand-file-name "lisp" user-emacs-directory))

;; Prefer a newer .el over a stale .elc when both exist.
(setq load-prefer-newer t)

;; Restore garbage-collection defaults raised in early-init.el.
(setq gc-cons-threshold (* 64 1024 1024)) ; 64 MiB
(setq gc-cons-percentage 0.1)

;; `M-x customize' writes to custom.el, never into this hand-written file.
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(when (file-exists-p custom-file)
  (load custom-file))

;; Modules, in dependency order.  `packages' comes last: awesome-tray tweaks
;; the mode-line faces and must run after the theme is applied.
(require 'core)
(require 'ui)
(require 'editing)
(require 'writing)
(require 'packages)

;;; init.el ends here
