;;; core.el --- Encoding, files, backups, persistence. -*- lexical-binding: t; -*-

;; Read and write everything as UTF-8 so Chinese and English coexist safely.
;; Emacs has defaulted to UTF-8 for years; pinning it avoids surprises when a
;; file has no encoding hint.
(set-language-environment "UTF-8")
(prefer-coding-system 'utf-8-unix)   ; new files: UTF-8 with Unix line endings
(setq locale-coding-system 'utf-8)

;; Type Chinese with the macOS input source (Pinyin, ...).  Do not use Emacs'
;; own `toggle-input-method' (C-\), which would fight the system IME.

;; Keep every temporary file out of the project directory so git stays clean.
;; Backups and auto-saves live under ~/.emacs.d/; lock files are disabled
;; (they would otherwise appear as .#name next to the file).
(defconst my/backup-dir   (expand-file-name "backups/"   user-emacs-directory))
(defconst my/autosave-dir (expand-file-name "auto-save/" user-emacs-directory))

(setq backup-directory-alist         `(("." . ,my/backup-dir)))
(setq auto-save-file-name-transforms `((".*" ,my/autosave-dir t)))
(setq version-control t)             ; numbered backups
(setq delete-old-versions t)
(setq kept-new-versions 6)
(setq kept-old-versions 2)
(setq create-lockfiles nil)          ; no .# lock files next to the file

(dolist (d (list my/backup-dir my/autosave-dir))
  (make-directory d t))

;; Remember where I left off between sessions: history, cursor position, and
;; the recently-opened file list all persist.
(savehist-mode 1)
(save-place-mode 1)
(recentf-mode 1)
(setq recentf-max-saved-items 100)

;; Reload buffers when the file changes on disk (git pull, sync tools).
(global-auto-revert-mode 1)

(provide 'core)
;;; core.el ends here
