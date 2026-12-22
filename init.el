;;; init.el --- Entry point; loads modules in order. -*- lexical-binding: t; -*-

;; This file only wires things together.  Behaviour lives in lisp/*.el,
;; one file per concern, so each piece stays small and easy to disable.
;;
;;   core.el     encoding, files, backups, persistence
;;   ui.el       theme, fonts, modeline, window chrome
;;   editing.el  keybindings, completion, which-key
;;   writing.el  markdown writing, CJK typesetting, spell-checking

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

;; Package management: the built-in package.el plus the built-in use-package
;; are all we need; nothing heavier is warranted for a single package.
;; NonGNU ELPA (the default archive) hosts markdown-mode, the only external
;; package we install.
(require 'package)
(package-initialize)
(unless package-archive-contents
  (package-refresh-contents))

(use-package markdown-mode
  :ensure t
  :mode (("\\.md\\'" . markdown-mode)
         ("\\.markdown\\'" . markdown-mode)))

;; Modules, in dependency order.
(require 'core)
(require 'ui)
(require 'editing)
(require 'writing)

;;; init.el ends here
