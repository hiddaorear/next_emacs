# Emacs 31.1 写作向配置 —— 架构设计与技术方案（v3）

> ⚠️ 协作约定：**git 操作一律由用户本人执行**，助手不运行任何 git 命令。

> 状态：**已落地并验证**（v3 增补：`lisp/packages.el` 第三方依赖层、awesome-tray、细光标）。
> 约定：本文档用中文；**配置文件内注释用英文**（目的先行，见 §1.3）。

---

## 1. 架构与目录结构

### 1.1 目录结构

```
~/.emacs.d/
├── early-init.el        # 首帧前：GC、窗口参数、禁用 package.el 自动初始化
├── init.el              # 入口：load-path、GC 恢复、custom-file、require 模块
├── custom.el            # 自动生成（M-x customize 写入，不污染 init.el）
├── .git/ .gitignore     # 配置本身也在 git 里（可回溯、可回滚）
└── lisp/
    ├── core.el          # 编码、文件、备份/自动保存/锁文件、持久化
    ├── ui.el            # 浅色主题、字体(Monaco + LXGW WenKai Mono)、行距、装饰
    ├── editing.el       # which-key、repeat-mode、编辑基础、键位
    ├── writing.el       # Markdown 写作、软换行、CJK 断行、填充、(可选)拼写
    └── packages.el      # 第三方依赖：包系统引导 + 外部包清单
```

### 1.2 设计考虑

| # | 决策 | 理由 |
|---|---|---|
| 1 | 用 `~/.emacs.d/`（而非 XDG `~/.config/emacs/`） | 已存在、兼容性最好、主流教程与工具都默认这里 |
| 2 | 模块化 `lisp/*.el`，单一职责 | 每个文件 < ~50 行；禁用某功能 = 删一个文件 + 注释一行 require |
| 3 | `early-init.el` 只放「首帧前必须生效」的项 | GC、窗口参数、禁 package.el；其余进 init/模块，职责清晰 |
| 4 | `custom.el` 分离 | `M-x customize` 永不污染手写配置，便于 diff 与回滚 |
| 5 | 加载顺序 core → ui → editing → writing → packages | 无环依赖；packages 最后加载，确保 awesome-tray 的 face 调整在主题之后 |
| 6 | 临时文件集中到 `~/.emacs.d/`，锁文件禁用 | 项目目录零污染、不影响 git（§2.3） |
| 7 | 注释「目的先行」 | 先一句话说这段做什么，再补充细节；不罗列功能 |

### 1.3 注释风格（示例）

```elisp
;; Keep every temporary file out of the project directory so git stays clean.
;; Backups and auto-saves live under ~/.emacs.d/; lock files are disabled
;; (they would otherwise appear as .#name next to the file).
```

---

## 2. 关键决策

### 2.1 Markdown 模式（已确认：方案 B）

**采用 `markdown-mode`** —— 唯一的外部包，用内置 `package.el` + 内置 `use-package` 从 NonGNU ELPA（默认源）安装。

- 已核实：`markdown-mode` **v2.8**，纯 Elisp、**零依赖**、仅需 Emacs 28.1+；成熟稳定，不慢、非新潮、无历史包袱。
- 好处：语法高亮、标题导航（imenu/outline）、列表自动续行。
- 破例理由：Emacs **没有内置 Markdown 模式**；「内置优先」的本意是「不重复造内置的轮子」，此包无内置等价物，故值得这唯一一次破例。

### 2.2 插件管理工具（回应你的提议）

**采用内置 `package.el` + 内置 `use-package`（use-package 自 Emacs 29 起已内置）。**

- 不用 straight / elpaca / leaf 等外部管理器：对本场景（0–1 个包）是过度工程，且偏「新潮」，违背你的原则。
- 若选方案 A（零外部包），则完全不需要包管理，`early-init.el` 里的 `package-enable-at-startup nil` 保持不变。

**完整 `init.el`（已按方案 B 定稿）：**

```elisp
;;; init.el --- Entry point; loads modules in order. -*- lexical-binding: t; -*-

;; This file only wires things together.  Behaviour lives in lisp/*.el,
;; one file per concern, so each piece stays small and easy to disable.
;;
;;   core.el      encoding, files, backups, persistence
;;   ui.el        theme, fonts, window chrome
;;   editing.el   editing behaviour, key hints
;;   writing.el   markdown writing, CJK typesetting
;;   packages.el  third-party packages (loaded last, after the theme)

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

;; Modules, in dependency order.  `packages' comes last: awesome-tray tweaks
;; the mode-line faces and must run after the theme is applied.
(require 'core)
(require 'ui)
(require 'editing)
(require 'writing)
(require 'packages)

;;; init.el ends here
```

### 2.3 临时文件策略（回应你的提议）

| 类型 | 位置 | 说明 |
|---|---|---|
| 备份 `~` 文件 | `~/.emacs.d/backups/` | 已做（core.el） |
| 自动保存 `#` 文件 | `~/.emacs.d/auto-save/` | 已做（core.el） |
| 锁文件 `.#` 文件 | **禁用**（`create-lockfiles nil`） | 新增；否则会出现在项目目录、污染 git |
| 会话恢复 | `~/.emacs.d/auto-save-list/` | Emacs 默认已在此，无需处理 |

### 2.4 已按你的要求锁定（无需再确认）

- 主题：`modus-operandi-tinted`（浅色暖白、非纯白、护眼，专为长时间阅读设计）。
- 字体：Latin `Monaco`（等宽）+ CJK `LXGW WenKai Mono`（等宽楷体），两种文字列对齐一致。
- 光标：`(hbar . 40)` —— 宽=字符宽、高=40px（= 30pt 字体的文字高度）的实心矩形（不含行距；不改字号）。
- 无写作自动补全：不装任何补全（company/corfu/…），也不开 `fido-vertical-mode`（那是 minibuffer 补全，一并去掉，最纯粹）。
- 编码：UTF-8 固定（Step 1 已做）。
- 终端：`emacs`/`emacsclient` 已软链（Step 1）；daemon 工作流见 Step 5。

### 2.5 第三方依赖层（`lisp/packages.el`，v3 增补）

所有第三方包只在**一个模块**里声明，避免 init.el 继续膨胀：

- 包系统引导（`package.el` + `use-package`，均为内置）从 init.el 移入本模块；
- `markdown-mode`：ELPA 包（NonGNU ELPA）→ `:ensure t`；
- `awesome-tray`：不在任何 ELPA 源 → 用内置 `package-vc` 的 `:vc (:url … :rev :newest)`（仓库无 release tag，故取最新 commit）；
- **加载顺序放最后**：它的 `:config` 用 `set-face-attribute` 改 mode-line face，必须在 `load-theme` 之后执行；
- 只启用写作相关模块：`location` / `file-path` / `mode-name` / `battery` / `date`（去掉了默认的 `belong`）。

**`init.el` 随之变薄**：删除包管理段，只 `require` 五个模块（core → ui → editing → writing → packages）。

### 2.6 CJK 行高 / 输入法抖动修复（v4 增补）

中文输入法打字时整行抖动，定位到三处根因，均已修复：

1. **`set-fontset-font t` 不生效**：`default-frame-alist` 的 `(font . "Monaco-30")` 让每个 GUI frame 拥有自己的 fontset（`fontset-startup`），`t` 改的只是 `fontset-default`。改为在 `after-make-frame-functions` 里对每个 frame 调 `(set-fontset-font nil 'han/'cjk-misc … frame)`。
2. **中英文字体 metrics 不一致**：LXGW WenKai Mono 同字号比 Monaco 高 2px → 含中文行 50px、纯英文 48px。用 `face-font-rescale-alist` 把 LXGW 缩 0.95。
3. **`line-spacing` 只作用于「以换行结尾的行」**：文件最后一行无换行 → 41px（其余 48），IME 组合时 41↔48 跳。`writing.el` 用 `after-change-functions` 自动补尾换行（不移动光标），`require-final-newline` 负责保存时。

---

## 3. 分步实施

### Step 1（已完成；含一处修订）

已安装并验证：`early-init.el`、`init.el`、`lisp/core.el`。
**修订**：`core.el` 增加锁文件禁用（`create-lockfiles nil`）。修订后完整内容：

```elisp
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
```

### Step 2 — UI 与字体（新建 `lisp/ui.el`）

```elisp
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
```

**init.el 变更**：`(require 'core)` 后加 `(require 'ui)`。

### Step 3 — 编辑与键位（新建 `lisp/editing.el`）

```elisp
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
```

**init.el 变更**：加 `(require 'editing)`。

### Step 4 — Markdown 写作（新建 `lisp/writing.el`）

```elisp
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
```

> `.md` / `.markdown` 到 `markdown-mode` 的映射由 `init.el` 里的 `:mode` 完成，无需在 `writing.el` 里再写。

### Step 5 — 终端 / daemon 工作流 + 端到端验证

```sh
emacs --daemon                 # 启动常驻服务（首次）
emacsclient -nw file.md        # 终端里打开（写作主路径）
emacsclient -c file.md         # GUI 窗口打开
emacsclient -e '(kill-emacs)'  # 关闭服务
```

可选别名（写入 `~/.zshrc`）：`alias e='emacsclient -nw -a ""'`（`-a ""` 表示服务未启动时自动拉起）。

---

## 4. 验证清单

- [ ] `emacs --batch -q -l ~/.emacs.d/init.el --eval '(message "OK")'` 无报错、退出码 0。
- [ ] GUI 打开 `.md`：中文楷体（LXGW WenKai Mono）、英文 Monaco、浅色主题、行距正常。
- [ ] 终端打开：中文用终端自身字体正常显示（Emacs 不改终端字体）。
- [ ] 输入中文（系统拼音）正常；不启用 `C-\`。
- [ ] `C-x` 停 0.6s 弹出 which-key 提示；`C-c w` 报词数/字符数。
- [ ] 保存文件后：项目目录**没有** `~`/`#`/`.#` 文件；`~/.emacs.d/backups/` 有备份。
- [ ] daemon 启动后 `emacsclient -nw` / `-c` 均能连接。
- [ ] `.md` 有语法高亮，`M-x imenu` 能列出标题。

---

## 5. 回滚

- 整体：`~/.emacs.d` 改名备份后恢复；软链 `rm /opt/homebrew/bin/{emacs,emacsclient}`。
- 单步：删对应 `lisp/*.el` 并移除 `init.el` 里对应 `require`。
- 每步前建议 `cp -r ~/.emacs.d ~/.emacs.d.bak-stepN`。

---

## 6. 已核实事实速查

- `markdown-mode` v2.8 在 NonGNU ELPA（默认源），依赖仅 Emacs 28.1+。
- 内置可用：`which-key-mode`、`repeat-mode`、`global-hl-line-mode`、`window-divider-mode`、`delete-selection-mode`、`count-words`、`text-scale-adjust`、`flyspell-mode`。
- 内置主题含 `modus-operandi`（浅）等；**`modus-themes` 辅助库 / `modus-themes-toggle` 不存在**，用 `M-x load-theme` 切换。
- `org-mode` 与 `markdown-mode` 均派生自 `text-mode`，故 `text-mode-hook` 同时覆盖两者。
- `word-wrap-by-category`、`mode-line-compact` 变量存在。
- 字体（已核实）：`Monaco`、`Menlo`、`SF Mono`；`LXGW WenKai Mono`（+Light/Medium）位于 `~/Library/Fonts/`。
- `count-words`：连续中文记 1 词，中文以「字符数」为准。
