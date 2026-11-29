# AGENTS.md — 本 Emacs 配置的要求

这个目录是我的 Emacs 配置仓库（`~/.emacs.d`）。配置的目标是：**简约** + **现代化**。

## 简约

- 只装用得上的包，不堆满功能。
- 延迟加载：`use-package` 用 `:defer` / `:commands`，启动不需要的东西不加载。
- 每个设置都要有注释，说明它为什么存在（配置文件里的注释就是文档）。
- 不做炫技、不做重复配置、不引入项目管理器等高级功能（当前就用内置 `C-x p`）。
- 少而精：同一个事实不在多处重复配置。

## 现代化

- 现代补全/输入栈：**vertico + orderless + consult + marginalia**（模糊匹配 + 边栏信息）
- **embark**：统一的点选/描述/操作系统（`C-.` / `C-;`）
- **diminish**：mode-line 上 minor mode 名称压缩显示
- **recentf**：最近打开的文件
- **visual-fill-column**：长文本居中（只对 text/org，代码保持紧凑）
- **magit / org**：延迟加载，开箱即用
- 自定义/自配置集中在 `early-init.el` / `init.el` / `custom.el`，`custom.el` 最后加载作为基线覆盖层

## 其他约定

- 中文输入：rime + rimel；`M-i` 为点石成金；代码区/字母后/大写字母时自动切英文
- 不要删除用户配置的文件、不要删除非自身内容，除非用户确认
- 更改后直接提交并推送（用户在本仓库上没特别说明时默认提交 + push）
- 不做过度的验证流程：改完直接提交，不要跑一堆 batch eval 来"确认"
