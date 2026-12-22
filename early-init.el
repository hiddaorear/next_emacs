;;; early-init.el --- Early startup settings. -*- lexical-binding: t; -*-

;; Loaded before `init.el' and before the first frame is created.
;; Keep this file minimal: only settings that must be applied early.

;; ---------------------------------------------------------------------------
;; Garbage collection
;; Collect rarely during startup, then restore sane values in `init.el'.
;; ---------------------------------------------------------------------------
(setq gc-cons-threshold most-positive-fixnum)
(setq gc-cons-percentage 0.6)

;; ---------------------------------------------------------------------------
;; Frame
;; Drop window chrome before the first frame is drawn (no flicker).
;; The menu bar stays reachable with F10 / `M-x menu-bar-mode'.
;; ---------------------------------------------------------------------------
(setq frame-inhibit-implied-resize t)   ; prevent resize caused by font changes
(setq default-frame-alist
      '((menu-bar-lines . 0)
        (tool-bar-lines . 0)
        (vertical-scroll-bars . nil)
        (horizontal-scroll-bars . nil)))

;; ---------------------------------------------------------------------------
;; Startup
;; No welcome screen, no noisy *scratch* banner.
;; ---------------------------------------------------------------------------
(setq inhibit-startup-screen t)
(setq initial-scratch-message nil)

;; We use only built-in packages, so skip package.el initialization.
(setq package-enable-at-startup nil)

;;; early-init.el ends here
