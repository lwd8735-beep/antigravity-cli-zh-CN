#!/bin/bash
set -euo pipefail

# 使用 NUL 分隔符从标准输入 JSON 中提取字段（避免使用 eval）
STATE="idle"
CWD=""
{
  IFS= read -r -d '' STATE && IFS= read -r -d '' CWD
} < <(
  jq -j '
    (.agent_state // "idle"), "\u0000",
    (.workspace.current_dir // ""), "\u0000"
  ' 2>/dev/null
) || { STATE="idle"; CWD=""; }

# 尝试从当前工作目录提取 CitC 工作区名称
if [ -n "$CWD" ]; then
  if [[ "$CWD" =~ /google/src/cloud/[^/]+/([^/]+) ]]; then
    WORKSPACE="${BASH_REMATCH[1]}"
  else
    WORKSPACE=$(basename -- "$CWD")
  fi
else
  WORKSPACE="未知"
fi

# 将状态映射为表情符号和中文标签
case "$STATE" in
  initializing) EMOJI="🚀"; STATE_LABEL="初始化中" ;;
  idle)         EMOJI="😴"; STATE_LABEL="空闲" ;;
  thinking)     EMOJI="🤔"; STATE_LABEL="思考中" ;;
  working)      EMOJI="🏃"; STATE_LABEL="执行中" ;;
  tool_use)     EMOJI="🛠️"; STATE_LABEL="工具调用" ;;
  *)            EMOJI="🤖"; STATE_LABEL="$STATE" ;;
esac

TITLE="$EMOJI $STATE_LABEL | $WORKSPACE"

printf '%s\n' "$TITLE"
