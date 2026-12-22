# CLI 状态栏示例

此目录包含一个示例脚本（`statusline.sh`），演示如何为 Antigravity CLI 创建自定义动态状态栏。

关于如何使用和配置状态栏脚本的更多详情，请参阅官方公开文档：
[https://antigravity.google/docs/cli-statusline](https://antigravity.google/docs/cli-statusline)

## 工作原理

`statusline.sh` 脚本会从标准输入读取包含 CLI 各种状态信息的 JSON 数据，然后：
1. 使用 `jq` 提取 `agent_state`、`vcs` 信息、上下文使用率以及终端尺寸等字段。
2. 计算可视化指示器，例如用于显示上下文窗口使用率的 Unicode 进度条。
3. 使用标准 ANSI 16 色代码对数据进行着色，以便视觉区分。
4. 根据可用终端宽度动态调整为单行或双行布局。

## 示例效果

### 默认状态栏
![默认状态栏](images/statusline-default.png)

### 审阅模式
![审阅模式状态栏](images/statusline-review.png)

### 工具执行
![工具执行状态栏](images/statusline-tool.png)
