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

;; Use LXGW WenKai Mono for Chinese.  The frame font set in default-frame-alist
;; gives every GUI frame its own fontset, so the CJK family has to be set on
;; that fontset, per frame -- a plain `(set-fontset-font t ...)' only changes
;; the default fontset, which such frames never consult.
(defun my/apply-cjk-font (frame)
  "Use LXGW WenKai Mono for Chinese characters on FRAME."
  (when (display-graphic-p frame)
    (dolist (charset '(han cjk-misc))
      (set-fontset-font nil charset
                        (font-spec :family "LXGW WenKai Mono")
                        frame))))

(add-hook 'after-make-frame-functions #'my/apply-cjk-font)
(my/apply-cjk-font (selected-frame))

;; LXGW WenKai Mono's line metrics are 2px taller than Monaco's at the same
;; point size.  While CJK IME composition flips between Latin and Chinese
;; glyphs, that made a line grow and shrink by 2px.  Rescale the CJK font
;; 5% smaller so both fonts produce the same line height.
(add-to-list 'face-font-rescale-alist '("LXGW WenKai Mono" . 0.95))

;; Comfortable line spacing, like classic book leading.  A cons cell sets the
;; space above and below a line; put all of it ABOVE, because the hbar cursor
;; is drawn at the bottom of the line box -- spacing below would push the
;; cursor away from the text.  Integer cons values are pixels: (8 . 0) keeps
;; the same 50px line height as the float 0.2 we used before.
(setq-default line-spacing '(8 . 0))

;; Quiet, tidy chrome: narrow fringes, thin dividers, a block cursor.
(fringe-mode '(4 . 4))
(window-divider-mode 1)

;; A slim vertical bar, 8px wide (the width is adjustable).  It is as tall as
;; the line box (~48px with the line-spacing above the text); `hbar' cannot
;; be made narrower -- its width is the glyph's own (18px Latin, 28px CJK).
(setq-default cursor-type '(bar . 8))
(setq frame-title-format '("%b — Emacs"))

;; Open GUI frames fullscreen for an immersive writing space.  Use `maximized'
;; instead of `fullboth' to fill the current Space instead of a new one.
(add-to-list 'default-frame-alist '(fullscreen . fullboth))

;; The bottom line -- minibuffer input, echo-area messages and the awesome-tray
;; strip -- uses a smaller default face than the text area.  Remap `default'
;; only in those buffers; the global default face (and the editing text) is
;; untouched.  0.75 of the 30pt default is about 22.5pt.
(defconst my/bottom-line-height 0.75)

(defun my/bottom-line-remap ()
  "Remap `default' to `my/bottom-line-height' in the current buffer."
  (unless (member (list :height my/bottom-line-height)
                  (cdr (assq 'default face-remapping-alist)))
    (face-remap-add-relative 'default :height my/bottom-line-height)))

(add-hook 'minibuffer-setup-hook #'my/bottom-line-remap)
(dolist (buf '(" *Minibuf-0*" " *Echo Area 0*" " *Echo Area 1*"))
  (with-current-buffer (get-buffer-create buf)
    (my/bottom-line-remap)))

;; A minibuffer round trip clears buffer-local state in ` *Minibuf-0*', so
;; restore its remap when the minibuffer is exited.
(defun my/remap-echo-area ()
  "Restore the bottom-line font remap in the echo-area buffer."
  (when (get-buffer " *Minibuf-0*")
    (with-current-buffer " *Minibuf-0*"
      (my/bottom-line-remap))))

(add-hook 'minibuffer-exit-hook #'my/remap-echo-area)

;; awesome-tray right-aligns its text with `:align-to', whose numbers count
;; columns in the frame's canonical character width.  Our bottom-line remap
;; makes the text 0.75 smaller, so scale that number by the same factor or the
;; tray stops short of the right edge and leaves a gap.
(defun my/awesome-tray-scale-align (orig text)
  "Call ORIG with TEXT, then align the tray text by its measured pixel width.
A number in a `:align-to' spec counts columns in the frame's canonical
character width.  The bottom line is scaled, so that count no longer
matches the text; measure the rendered text instead."
  (funcall orig text)
  (when (and (bound-and-true-p awesome-tray-mode)
             (eq awesome-tray-position 'right)
             (stringp awesome-tray-text))
    (let* ((s awesome-tray-text)
           (off (if awesome-tray-second-line 1 0))
           (disp (get-text-property off 'display s)))
      (when (and (consp disp) (eq (car disp) 'space))
        (let ((al (plist-get (cdr disp) :align-to)))
          (when (and (consp al) (eq (car al) '-) (numberp (car (last al))))
            (let* ((wid (car (last al)))
                   (win (catch 'win
                          (dolist (fr (frame-list))
                            (when (eq (framep fr) 'ns)
                              (let ((w (minibuffer-window fr)))
                                (when (and (window-live-p w)
                                           (eq (window-buffer w) (get-buffer " *Minibuf-0*")))
                                  (throw 'win w))))))))
              ;; Without a GUI window to measure in, keep the original
              ;; (unscaled) column count: it overstates the room the smaller
              ;; text needs, so it leaves a gap but never wraps.
              (when win
                (let* ((from (+ (with-current-buffer " *Minibuf-0*" (point-min))
                                off 2))
                       (to (with-current-buffer " *Minibuf-0*" (point-max)))
                       (px (car (with-selected-frame (window-frame win)
                                  (window-text-pixel-size win from to)))))
                  (when (> px (* 0.5 (frame-char-width (window-frame win)) wid))
                    (let* ((cols (+ (/ px (float (frame-char-width (window-frame win))))
                                    0.1))
                           (newal (append (butlast al) (list cols)))
                           (newdisp (cons 'space (plist-put (copy-sequence (cdr disp))
                                                            :align-to newal))))
                      (put-text-property off (+ off 2) 'display newdisp s)
                      (setq awesome-tray-text s)
                      (dolist (o awesome-tray-overlays)
                        (when (overlay-buffer o)
                          (overlay-put o 'after-string s)))
                      (with-current-buffer " *Minibuf-0*"
                        (let ((inhibit-read-only t))
                          (delete-region (point-min) (point-max))
                          (insert s))))))))))))))

(with-eval-after-load 'awesome-tray
  (advice-add 'awesome-tray-set-text :around #'my/awesome-tray-scale-align)
  (add-hook 'after-make-frame-functions
            (lambda (&rest _)
              (run-at-time 0.05 nil #'awesome-tray-update))))

(provide 'ui)
;;; ui.el ends here
