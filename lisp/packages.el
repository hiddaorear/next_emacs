;;; packages.el --- Third-party packages: bootstrap and inventory. -*- lexical-binding: t; -*-

;; This is the only file that knows about third-party packages.  Package
;; management is the built-in package.el plus the built-in use-package, which
;; is enough for this small set; no external manager is needed.
;;
;; Loaded last: `awesome-tray' adjusts the mode-line faces in its :config, and
;; that has to happen after the theme in ui.el has been applied.

;; Start the built-in package system so installed packages and their autoloads
;; are available to the use-package declarations below.
(require 'package)
(package-initialize)
(unless package-archive-contents
  (package-refresh-contents))

;; markdown-mode: Emacs has no built-in Markdown mode.  The one package that
;; comes from an ELPA archive (NonGNU ELPA, the default).
(use-package markdown-mode
  :ensure t
  :mode (("\\.md\\'" . markdown-mode)
         ("\\.markdown\\'" . markdown-mode)))

;; awesome-tray: a thin tray that replaces the mode line with a single quiet
;; line (location, file, mode, battery, date).  It is not on any ELPA archive,
;; so install it from GitHub with the built-in package-vc; the repo has no
;; release tags, so `:rev :newest' takes the latest commit.
(use-package awesome-tray
  :vc (:url "https://github.com/manateelazycat/awesome-tray" :rev :newest)
  :config
  ;; Writing-oriented modules: cursor location, file path, mode, battery, date.
  (setq awesome-tray-active-modules
        '("location" "file-path" "mode-name" "battery" "date"))
  (awesome-tray-mode 1))

(provide 'packages)
;;; packages.el ends here
