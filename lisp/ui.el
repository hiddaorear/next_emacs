;;; ui.el --- Theme, fonts, and window chrome. -*- lexical-binding: t; -*-

;; A light, slightly warm theme that stays comfortable over long reading
;; sessions.  Modus Operandi (tinted) keeps the accessible high-contrast
;; design but replaces the pure-white background with a softer off-white.
;; Switch any time with `M-x load-theme' (e.g. modus-vivendi for dark,
;; tango for a classic grey IDE look).
(load-theme 'modus-operandi-tinted t)

;; Default font (GUI).  The `:font' form plus the frame parameter is the most
;; reliable way to set it on macOS.  This Retina build renders a point size
;; noticeably smaller than other apps, so 30pt gives a comfortable ~20pt look.
(add-to-list 'default-frame-alist '(font . "Monaco-30"))
(set-face-attribute 'default nil :font "Monaco-30")

(let ((cjk "LXGW WenKai Mono"))        ; monospace Kai, pairs with Monaco
  (dolist (charset '(han cjk-misc))
    (set-fontset-font t charset (font-spec :family cjk))))

;; Comfortable line spacing, like classic book leading.  A cons cell sets the
;; space above and below a line; put all of it ABOVE, because the hbar cursor
;; is drawn at the bottom of the line box -- spacing below would push the
;; cursor away from the text.  Integer cons values are pixels: (8 . 0) keeps
;; the same 50px line height as the float 0.2 we used before.
(setq-default line-spacing '(8 . 0))

;; Quiet, tidy chrome: narrow fringes, thin dividers, a block cursor.
(fringe-mode '(4 . 4))
(window-divider-mode 1)

;; A filled rectangle the size of the text.  The font height is 40px at 30pt;
;; the line box is 50px because of line-spacing, which made a `box' cursor
;; look too tall.  `hbar' lets us set the height to the font height exactly.
(setq-default cursor-type '(hbar . 40))
(setq frame-title-format '("%b — Emacs"))

;; Open GUI frames fullscreen for an immersive writing space.  Use `maximized'
;; instead of `fullboth' to fill the current Space instead of a new one.
(add-to-list 'default-frame-alist '(fullscreen . fullboth))

(provide 'ui)
;;; ui.el ends here
