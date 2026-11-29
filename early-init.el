;; -*- lexical-binding: t; -*-
;; early-init.el：GUI 帧创建前加载，只放帧级/启动级配置。

;; 在 GUI 显示前完全禁用包管理自动启动，避免闪烁
(setq package-enable-at-startup nil
      inhibit-startup-screen t
      inhibit-splash-screen t
      inhibit-startup-echo-area-message t)

;;; 帧参数（所有 frame 都生效，含初始帧）
;; initial-frame-alist 只影响初始帧，且在 GUI 最早初始化阶段被读取；
;; default-frame-alist 同时用于初始帧和之后新建的所有帧
;; （初始帧 = append initial-frame-alist default-frame-alist）。
;; 所以所有帧级 UI 设置都放这里——都是 frame parameter，
;; 放到这个 alist 里只需一处配置。

;; 初始帧：120x35 居中（0.5 表示居中）
(setq initial-frame-alist
      '((left . 0.5) (top . 0.5)
        (width . 120) (height . 35)))

;; 菜单/工具栏/滚动条/内边距/半透明背景
;; （内边距、透明只在 X11 + compositing 下生效；GNOME Wayland 不支持窗口透明）
(setq default-frame-alist
      (append '((menu-bar-lines . 0)
                (tool-bar-lines . 0)
                (vertical-scroll-bars . nil)
                (internal-border-width . 12)
                (alpha-background . 88)
                (left-fringe-width . 0)
                (right-fringe-width . 0))
              default-frame-alist))

;; 启动时进入 scratch，不显示帮助注释
(setq initial-buffer-choice t
      initial-scratch-message nil)
