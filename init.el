;; -*- lexical-binding: t; -*-

;;; ---------- 基础 ----------

(require 'package)

(add-to-list 'package-archives
             '("melpa" . "https://melpa.org/packages/")
             t)

;; custom.el：Custom 保存自定义到这里。
;; 只 setq 可以让 Custom 知道保存位置，加载（load）放到文件末尾
;; —— 这样 init.el 里的设置作为基线，custom.el 里的值会覆盖它
(setq custom-file (locate-user-emacs-file "custom.el"))

;; 不在启动时刷新包列表（会卡在网络连接）。
;; 需要更新时手动运行 M-x package-refresh-contents
(package-initialize)

(unless (package-installed-p 'use-package)
  (package-refresh-contents)
  (package-install 'use-package))

(require 'use-package)

;;; ---------- 基础配置 ----------

;; 语言环境与编码：强制 UTF-8，避免 LANG=zh_CN.UTF-8 下 Emacs 进入
;; Chinese-GBK 语言环境（从而把 default-input-method 改成 chinese-py-punct）
(set-language-environment "UTF-8")
(set-default-coding-systems 'utf-8)

;; 编辑增强
;; 选中区域直接输入即覆盖选区，不用先删再打
(delete-selection-mode 1)
;; 记住每个文件上次的光标位置，重开文件时恢复（通过 places 文件持久化）
(save-place-mode 1)
;; 关掉错误响铃的声音
(setq ring-bell-function 'ignore)
;; 全局缩进用空格而非 Tab 字符（和 tab-width 一起作用于新缓冲区）
(setq-default indent-tabs-mode nil
              tab-width 4)
;; TAB：'complete 行为 = 先缩进当前行，若该行已经缩进，再尝试补全光标处的东西
(setq tab-always-indent 'complete)
;; kill 之前不重复保存：kill ring 中不会存入和上次相同的内容
(setq kill-do-not-save-duplicates t)
;; 系统剪贴板内容会在 kill 前先存入 kill ring，避免被 Emacs kill 覆盖
(setq save-interprogram-paste-before-kill t)
;; 窗口分屏方向：
;; - split-width-threshold 170：窗口宽度 ≥170 列时才允许左右（横向）分屏
;; - split-height-threshold nil：禁止纵向（上下）分屏（除非当前窗口是唯一窗口或其余全是专用窗口）
(setq split-width-threshold 170
      split-height-threshold nil)
;; 光标靠近窗口边缘少于 5 行时提前滚动；scroll-conservatively 101 表示滚动尽量保守（少跳动）
(setq scroll-margin 5
      scroll-conservatively 101)

;; 文件自动刷新：外部修改（git pull、其他程序）时自动重新加载，
;; 避免 buffer 显示过期内容
(global-auto-revert-mode 1)

;; 防止生成多余文件：备份与自动保存集中存到 ~/.emacs.d/{backups,auto-save}
(setq backup-directory-alist
      `(("." . ,(expand-file-name "backups/" user-emacs-directory))))
(setq auto-save-file-name-transforms
      `((".*" ,(expand-file-name "auto-save/" user-emacs-directory) t)))
(setq create-lockfiles nil)

;; elisp 括号自动补全
(add-hook 'emacs-lisp-mode-hook #'electric-pair-local-mode)

;;; ---------- 输入法（Rime/RiMEL）----------

;; 启动时默认英文（不激活任何输入法）。
;; 环境 LANG=zh_CN.UTF-8 时，Emacs 会把语言环境设成 Chinese-GBK，
;; 自动把 default-input-method 设为 chinese-py-punct——这里显式覆盖回 rimel。
;; 注意：default-input-method 只是 C-\ （toggle-input-method）的默认选择，
;; 不会在启动时自动激活；启动后并未开启任何输入法。
;; C-\ ：无 IM 时直接切换到 rimel，有 IM 时直接切回英文。
(setq default-input-method "rimel")

;; posframe（RiMEL 候选框用）
(use-package posframe :ensure t)

(use-package rimel
  :ensure t
  :custom
  ;; 光标位置显示 commit-text-preview（候选中文），不显示原始拼音
  (rimel-inline-preedit 'candidate)
  ;; 候选框里去掉 [preedit] 前缀（不再显示全拼拼音）
  (rimel-candidate-show-preedit nil)
  (rimel-show-candidate 'posframe)
  (rimel-posframe-properties
   '(:internal-border-width 8
     :left-fringe 8
     :right-fringe 8))
  ;; 自动切换中英文：代码区 / 字母后 / 大写字母时自动英文
  (rimel-disable-predicates
   '(rimel-predicate-prog-in-code-p
     rimel-predicate-after-alphabet-char-p
     rimel-predicate-current-uppercase-letter-p))
  ;; 点石成金：光标前的拼音编码转中文（半角标点可切换全半角）
  :config
  ;; M-i → rimel-convert-string-at-point（注意 M-i 原为 tab-to-tab-stop，TAB 仍有效）
  (global-set-key (kbd "M-i") #'rimel-convert-string-at-point))

;;; ---------- UI / 外观 ----------

;; 帧标题栏文本不显示
(setq frame-title-format nil)

;; 打开帮助文档时光标自动跳到 Help 窗口（always）
(setq help-window-select t)

;; 字体：英文 FiraCode Nerd Font Mono + 中文 LXGW WenKai Mono GB
(set-face-attribute 'default nil :family "FiraCode Nerd Font Mono" :height 140)
(set-fontset-font "fontset-default" 'han "LXGW WenKai Mono GB")

;; 主题：doom-themes（去掉 mode-line 4px 不透明 box 行，使状态栏背景透明）
(use-package doom-themes
  :ensure t
  :custom
  (doom-one-padded-modeline nil)
  :config
  (load-theme 'doom-one t)
  (doom-themes-visual-bell-config))

;; 状态栏右侧显示时间（默认 load-average 关掉，干净一点）
(setq display-time-format "%H:%M"
      display-time-default-load-average nil)
(display-time-mode 1)

;; 时间右对齐：mode-line-format 中 mode-line-format-right-align 之后的元素右对齐；
;; mode-line-misc-info 显示 global-mode-string（display-time 写入的时间）。其余左对齐。
(setq-default mode-line-format
              '("%e"
                mode-line-front-space
                mode-line-mule-info
                mode-line-client
                mode-line-modified
                mode-line-remote
                mode-line-window-dedicated
                mode-line-frame-identification
                mode-line-buffer-identification
                "   "
                mode-line-position
                (project-mode-line project-mode-line-format)
                (vc-mode vc-mode)
                "  "
                mode-line-modes
                mode-line-format-right-align
                mode-line-misc-info
                mode-line-end-spaces))

;;; ---------- 行号 ----------

;; 默认不显示行号；C-c u l 切换（相对行号）
(setq display-line-numbers-type 'relative
      display-line-numbers-width 4)

(defun my/toggle-line-numbers ()
  (interactive)
  (display-line-numbers-mode 'toggle))

(global-set-key (kbd "C-c u l") #'my/toggle-line-numbers)


;;; ---------- Magit 与 Org（按需加载）----------

;; Magit：Git 集成。:commands 使其延迟加载——只有首次真正执行
;; magit-status / magit-log / magit-diff 时才加载，启动不需要。
(use-package magit
  :ensure t
  :commands (magit-status magit-log magit-diff)
  :config
  ;; 传统的 Magit 入口键
  (global-set-key (kbd "C-x g") #'magit-status))

;; Org：笔记/大纲。:defer 延迟加载，仅在第一次打开 org 文件或运行
;; org-mode 时才加载。
(use-package org
  :ensure t
  :defer t
  :config
  (setq org-startup-folded 'showeverything
        org-hide-emphasis-markers t
        org-return-follows-link t)
  ;; org-babel：执行代码块（写笔记够用时默认只开 emacs-lisp）
  (org-babel-do-load-languages
   'org-block-list '((emacs-lisp . t))))

;;; ---------- 补全与快捷键提示 ----------

(use-package vertico
  :ensure t
  :init (vertico-mode))

(use-package orderless
  :ensure t
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles partial-completion))))
  (completion-pcm-leading-wildcard t))

(use-package which-key
  :ensure t
  :init (which-key-mode 1))

;;; ---------- 现代体验（Consult / Marginalia / Embark / Diminish / Recentf / VFC）----------

;; diminish：模式行上的 minor mode 名称压缩显示
(use-package diminish
  :ensure t
  :config
  (diminish 'vertico-mode)
  (diminish 'which-key-mode)
  (diminish 'display-line-numbers-mode))

;; recentf：记住最近打开过的文件
(recentf-mode 1)

;; visual-fill-column：长文本列居中。只对 text/org 用——代码保持紧凑
(use-package visual-fill-column
  :ensure t
  :hook ((text-mode . visual-fill-column-mode)
         (org-mode . visual-fill-column-mode))
  :custom
  (visual-fill-column-width 74)
  (visual-fill-column-center-text t))

;; consult：搜索/跳转。与 vertico + marginalia 一套
;; C-x C-f 走 fd：模糊匹配文件名（不用正则），且默认 respect .gitignore、
;; 只排除 .git、隐藏文件（如 .emacs.d/init.el）照常显示
(setq consult-fd-args '((if (executable-find "fdfind" 'remote) "fdfind" "fd")
                          "--full-path --color=never --hidden --exclude .git"))
(use-package consult
  :ensure t
  :bind
  (("C-x C-f" . consult-fd)
   ("C-x C-r" . consult-recent-file)
   ("C-x b" . consult-buffer)))

;; marginalia：补全弹窗边栏信息（consult 的一套）
(use-package marginalia
  :ensure t
  :init (marginalia-mode))

;; embark：统一的点选/描述/操作动词系统
(use-package embark
  :ensure t
  :bind
  (("C-." . embark-act)
   ("C-;" . embark-dwim)))

;; embark-consult：Embark + Consult 的集成（embark 的导出动作配合 consult 搜索命令）
(use-package embark-consult
  :ensure t)

;;; ---------- 终端模拟器 ----------

;; Ghostty 终端模拟器（libghostty-vt）
(use-package ghostel
  :ensure t
  :custom
  (ghostel-module-auto-install 'download))

;;; custom.el 加载在最后：让用户在 Custom 里保存的设置覆盖 init.el 的基线
(load custom-file 'noerror)
