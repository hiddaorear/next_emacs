;;; ui.el --- Theme, fonts, and window chrome. -*- lexical-binding: t; -*-

;; A light, slightly warm theme that stays comfortable over long reading
;; sessions.  Modus Operandi (tinted) keeps the accessible high-contrast
;; design but replaces the pure-white background with a softer off-white.
;; Switch any time with `M-x load-theme' (e.g. modus-vivendi for dark,
;; tango for a classic grey IDE look).
(load-theme 'modus-operandi-tinted t)

;; Pair a clean Latin monospace with a matching Chinese monospace so the two
;; scripts stay aligned in code blocks and tables.  GUI only: a terminal frame
;; always uses the terminal's own font.
(set-face-attribute 'default nil
                    :family "Monaco" :height 200)    ; 200 = 20 pt

(let ((cjk "LXGW WenKai Mono"))        ; monospace Kai, pairs with Monaco
  (dolist (charset '(han cjk-misc))
    (set-fontset-font t charset (font-spec :family cjk))))

;; Comfortable line spacing, like classic book leading.  A fraction of the
;; line height; kept moderate so the cursor bar stays in proportion to text.
(setq-default line-spacing 0.2)

;; Quiet, tidy chrome: narrow fringes, thin dividers, a text-like cursor.
(fringe-mode '(4 . 4))
(window-divider-mode 1)
(setq-default cursor-type 'bar)
(setq frame-title-format '("%b — Emacs"))

;; Open GUI frames fullscreen for an immersive writing space.  Use `maximized'
;; instead of `fullboth' to fill the current Space instead of a new one.
(add-to-list 'default-frame-alist '(fullscreen . fullboth))

(provide 'ui)
;;; ui.el ends here
