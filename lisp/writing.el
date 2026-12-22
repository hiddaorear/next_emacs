;;; writing.el --- Markdown writing. -*- lexical-binding: t; -*-

;; Soft-wrap prose: long lines wrap visually instead of inserting hard
;; newlines (better for git diffs and later reformatting).  The text-mode hook
;; also covers markdown-mode, which is derived from text-mode.
(add-hook 'text-mode-hook #'visual-line-mode)
(setq word-wrap-by-category t)           ; cleaner CJK line breaking

;; Show line numbers in the left margin (built-in, fast C implementation).
(add-hook 'text-mode-hook #'display-line-numbers-mode)

;; `line-spacing' is applied to a display line via its newline, so a final
;; line without a trailing newline is shorter -- and its height jumps while
;; CJK IME composition is active.  Keep a trailing newline while editing
;; (`require-final-newline' already handles saving).
(defun my/ensure-final-newline (&rest _)
  "Give the current buffer a trailing newline without moving point."
  (when (and (not buffer-read-only)
             (> (buffer-size) 0)
             (not (eq (char-before (point-max)) ?\n)))
    (let ((was-eob (eobp))
          (inhibit-modification-hooks t))
      (save-excursion
        (goto-char (point-max))
        (insert "\n"))
      (when was-eob
        (goto-char (1- (point-max)))))))

(add-hook 'text-mode-hook
          (lambda ()
            (add-hook 'after-change-functions #'my/ensure-final-newline nil t)))

;; Paragraph filling and sentence handling.
(setq-default fill-column 80)
(setq sentence-end-double-space nil)     ; one space after a period is enough

;; English spell-checking, only if you want it (needs `brew install aspell').
;; Enable per-buffer with `M-x flyspell-mode', or uncomment the hook below.
;; (add-hook 'text-mode-hook #'flyspell-mode)

(provide 'writing)
;;; writing.el ends here
