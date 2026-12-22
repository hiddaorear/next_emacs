;;; editing.el --- Editing behaviour and key hints. -*- lexical-binding: t; -*-

;; Show the available keys after a prefix so Emacs stays discoverable.
;; which-key is built-in since Emacs 30.
(which-key-mode 1)
(setq which-key-idle-delay 0.6)         ; show hints after 0.6 s

;; Let many commands repeat with a single key instead of the full chord.
;; e.g. C-x C-= (enlarge text), then keep pressing = or -.
(repeat-mode 1)

;; Small, predictable editing conveniences.  No text completion: writing is
;; deliberately hand-typed.
(setq-default indent-tabs-mode nil)      ; spaces, never tabs
(delete-selection-mode 1)                ; typing over a selection replaces it

;; A quick word/character count (C-c + letter is reserved for the user).
(global-set-key (kbd "C-c w") #'count-words)

(provide 'editing)
;;; editing.el ends here
