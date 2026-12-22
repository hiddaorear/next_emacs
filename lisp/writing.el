;;; writing.el --- Markdown writing. -*- lexical-binding: t; -*-

;; Soft-wrap prose: long lines wrap visually instead of inserting hard
;; newlines (better for git diffs and later reformatting).  The text-mode hook
;; also covers markdown-mode, which is derived from text-mode.
(add-hook 'text-mode-hook #'visual-line-mode)
(setq word-wrap-by-category t)           ; cleaner CJK line breaking

;; Paragraph filling and sentence handling.
(setq-default fill-column 80)
(setq sentence-end-double-space nil)     ; one space after a period is enough

;; English spell-checking, only if you want it (needs `brew install aspell').
;; Enable per-buffer with `M-x flyspell-mode', or uncomment the hook below.
;; (add-hook 'text-mode-hook #'flyspell-mode)

(provide 'writing)
;;; writing.el ends here
