# CLI 窗口标题示例

此目录包含一个示例脚本（`title.sh`），演示如何根据代理当前状态动态自定义 Antigravity CLI 的终端窗口标题。

关于如何使用和配置窗口标题脚本的更多详情，请参阅官方公开文档：
[https://antigravity.google/docs/cli-title](https://antigravity.google/docs/cli-title)

## 工作原理

`title.sh` 脚本会从标准输入读取包含代理实时状态与上下文信息的 JSON 数据，然后：
1. 使用 `jq` 提取 `agent_state` 和 `workspace.current_dir`。
2. 解析当前目录以获取简短的工作区名称（对 CitC 工作区有特殊处理）。
3. 将代理状态映射为对应的表情符号与中文状态（例如：🤔 思考中、🛠️ 工具调用、😴 空闲）。
4. 按 `[表情] [状态] | [工作区]` 格式输出标题字符串。

## 示例效果

### 空闲状态
![空闲状态标题](images/title-idle.png)

### 审阅模式
![审阅模式标题](images/title-review.png)

### 工具确认
![工具确认标题](images/title-tool-confirmation.png)
