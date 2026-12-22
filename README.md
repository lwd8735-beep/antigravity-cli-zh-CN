# Antigravity CLI

Antigravity CLI 能够理解你的代码库，在获得你授权后执行编辑并运行命令——一切都可以直接在终端中完成。

- **官方文档**: [antigravity.google/docs/cli/overview](https://antigravity.google/docs/cli/overview)
- **官方网站**: [antigravity.google/product/antigravity-cli](https://antigravity.google/product/antigravity-cli)

![Antigravity CLI 演示](agy-cli-demo.gif)

---

Antigravity CLI 将 Antigravity 2.0 的核心能力（多步推理、多文件编辑、工具调用与持久化历史记录）直接带入终端。它针对键盘驱动的工作流和远程 SSH 会话进行了优化，资源占用极低。

---

## 核心特性一览

| 特性 | Antigravity CLI | Antigravity 2.0 |
| :--- | :--- | :--- |
| **核心定位** | 速度、键盘效率、低资源占用 | 全面功能、可视化编排、项目管理 |
| **界面形态** | 终端用户界面（TUI） | 完整的富交互图形界面应用（GUI） |
| **适用工作流** | SSH/远程会话、键盘优先 | 本地工作区、重度编排 |
| **代理引擎** | 共享核心代理引擎 | 共享核心代理引擎 |

---

## 集成特性

- **共享代理引擎**：两种界面运行在同一套核心代理引擎上，改进会同时生效。
- **共享设置**：偏好设置与权限配置双向同步。
- **会话导出**：可将终端会话导出到 Antigravity 2.0 图形界面继续工作。

---

## 安装

### macOS / Linux
```bash
curl -fsSL https://antigravity.google/cli/install.sh | bash
```

### Windows PowerShell
```powershell
irm https://antigravity.google/cli/install.ps1 | iex
```

### Windows CMD
```cmd
curl -fsSL https://antigravity.google/cli/install.cmd -o install.cmd && install.cmd && del install.cmd
```

## 使用方法

安装完成后，运行以下命令启动 Antigravity CLI：

```bash
agy
```

---

## 身份认证

CLI 通过系统密钥环进行身份认证；如果没有活动会话，则回退至 Google 登录。

- **本地环境**：自动打开默认浏览器。
- **远程 / SSH**：自动检测 SSH 会话，并打印授权链接供你在本地完成登录。
- **退出登录**：运行 `/logout` 清除已保存的凭据。

> [!NOTE]
> 企业版访问请在引导流程中关联你的 GCP 项目。详情请参阅企业版文档页面。

---

## 服务条款与数据使用

> [!WARNING]
> 已知 AI 编程代理存在一定的安全风险，包括自主代码执行、数据泄露、提示词注入以及供应链风险。请务必监控并验证代理执行的所有操作。

使用 Antigravity CLI 即表示你同意在遵守《Google 服务条款》和《Google 隐私权政策》的前提下，允许 Google 收集并使用你的交互数据以改进产品。你可以随时在设置中选择退出。

### 法律与隐私链接

- **服务条款**: [antigravity.google/terms](https://antigravity.google/terms)
- **隐私权政策**: [policies.google.com/privacy](https://policies.google.com/privacy)
