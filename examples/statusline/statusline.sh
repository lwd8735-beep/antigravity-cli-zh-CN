#!/bin/bash
set -euo pipefail

# ─── ANSI 颜色辅助变量（仅使用标准 16 色调色板） ────────────────────────────
R="\033[0m"         # 重置
B="\033[1m"         # 加粗
D="\033[2m"         # 暗淡
I="\033[3m"         # 斜体

# 前景强调色（标准 16 色）
FG_BLACK="\033[30m"
FG_RED="\033[31m"
FG_GREEN="\033[32m"
FG_YELLOW="\033[33m"
FG_BLUE="\033[34m"
FG_MAGENTA="\033[35m"
FG_CYAN="\033[36m"
FG_WHITE="\033[37m"

FG_GRAY="\033[90m"
FG_BRIGHT_RED="\033[91m"
FG_BRIGHT_GREEN="\033[92m"
FG_BRIGHT_YELLOW="\033[93m"
FG_BRIGHT_BLUE="\033[94m"
FG_BRIGHT_MAGENTA="\033[95m"
FG_BRIGHT_CYAN="\033[96m"
FG_BRIGHT_WHITE="\033[97m"

# 数字高亮颜色
NUM_COLOR="${FG_BRIGHT_WHITE}${B}"

# ─── 从标准输入解析 JSON（单次调用 jq 以提升性能） ───────────────────────────
# 一次性提取所有字段，避免重复启动 8 次 jq 进程。
{
  read -r STATE
  read -r USED_PCT
  read -r VCS_BRANCH
  read -r VCS_DIRTY
  read -r SANDBOX
  read -r ARTIFACTS
  read -r SUBAGENTS
  read -r BG_TASKS
  read -r MODEL
  read -r COLS
} <<< "$(
  jq -r '
    (.agent_state // "idle"),
    (.context_window.used_percentage // 0),
    (.vcs.branch // ""),
    (.vcs.dirty // false),
    (.sandbox.enabled // false),
    (.artifact_count // 0),
    (if .subagents | type == "array" then (.subagents | length) else 0 end),
    (.task_count // 0),
    (.model.display_name // ""),
    (.terminal_width // 80)
  ' 2>/dev/null || printf "idle\n0\n\nfalse\nfalse\n0\n0\n0\n\n80\n"
)"

# ─── 计算值 ──────────────────────────────────────────────────────────────────
# 使用 LC_NUMERIC=C 防止在逗号作为小数点的语言环境下 bash printf 报错
PCT_FMT=$(LC_NUMERIC=C printf "%.1f" "$USED_PCT")
PCT_INT=${USED_PCT%.*}; PCT_INT=${PCT_INT:-0}

# ─── 状态指示器（无背景色） ──────────────────────────────────────────────────
case "$STATE" in
  idle)     S="${FG_BRIGHT_GREEN}${B}● 就绪${R}" ;;
  thinking) S="${FG_BRIGHT_YELLOW}${B}◆ 思考中${R}" ;;
  working)  S="${FG_BRIGHT_CYAN}${B}⚙ 执行中${R}" ;;
  tool_use) S="${FG_BRIGHT_MAGENTA}${B}🔧 工具调用${R}" ;;
  *)        S="${FG_WHITE}${B}⏳ $(echo "$STATE" | tr '[:lower:]' '[:upper:]')${R}" ;;
esac

# ─── 版本控制分支 ────────────────────────────────────────────────────────────
V=""
if [ -n "$VCS_BRANCH" ]; then
  if [ "$VCS_DIRTY" = "true" ]; then
    V="${FG_GRAY} ╱ ${FG_BRIGHT_RED}${VCS_BRANCH}${FG_BRIGHT_YELLOW}*${R}"
  else
    V="${FG_GRAY} ╱ ${FG_BRIGHT_BLUE}${VCS_BRANCH}${R}"
  fi
fi

# ─── 模型名称 ────────────────────────────────────────────────────────────────
M=""
if [ -n "$MODEL" ]; then
  M="${FG_GRAY} ╱ ${FG_BRIGHT_MAGENTA}${I}${MODEL}${R}"
fi

# ─── 沙盒状态徽章 ────────────────────────────────────────────────────────────
if [ "$SANDBOX" = "true" ]; then
  SB="${FG_GRAY}沙盒 ${FG_BRIGHT_GREEN}${B}开启${R}"
else
  SB="${FG_GRAY}沙盒 关闭${R}"
fi

# ─── 上下文进度条（15 段，精细 Unicode 块字符） ─────────────────────────────
BAR_LEN=15
FILLED=$((PCT_INT * BAR_LEN / 100))
REMAINDER=$(( (PCT_INT * BAR_LEN) % 100 ))

# 根据使用百分比选择颜色
if [ "$PCT_INT" -ge 90 ]; then
  BAR_COLOR="$FG_BRIGHT_RED"
elif [ "$PCT_INT" -ge 60 ]; then
  BAR_COLOR="$FG_BRIGHT_YELLOW"
else
  BAR_COLOR="$FG_BRIGHT_WHITE"
fi

# 构建进度条，末尾块支持局部填充
BAR=""
for ((i = 0; i < BAR_LEN; i++)); do
  if [ "$i" -lt "$FILLED" ]; then
    BAR="${BAR}█"
  elif [ "$i" -eq "$FILLED" ]; then
    if [ "$REMAINDER" -ge 75 ]; then
      BAR="${BAR}▓"
    elif [ "$REMAINDER" -ge 50 ]; then
      BAR="${BAR}▒"
    elif [ "$REMAINDER" -ge 25 ]; then
      BAR="${BAR}░"
    else
      BAR="${BAR}·"
    fi
  else
    BAR="${BAR}·"
  fi
done

# ─── 统计指标 ────────────────────────────────────────────────────────────────
CTX="${FG_GRAY}上下文 ${BAR_COLOR}${BAR} ${NUM_COLOR}${PCT_FMT}%${R}"
ART_FMT="${FG_GRAY}产物 ${NUM_COLOR}${ARTIFACTS}${R}"
SUB_FMT="${FG_GRAY}子代理 ${NUM_COLOR}${SUBAGENTS}${R}"
BG_FMT="${FG_GRAY}任务 ${NUM_COLOR}${BG_TASKS}${R}"

# ─── 分隔符 ──────────────────────────────────────────────────────────────────
DOT="${FG_GRAY} · ${R}"

# ─── 输出布局 ────────────────────────────────────────────────────────────────
LINE1="${S}${M}${V}"
LINE2=" ${CTX}${DOT}${ART_FMT}${DOT}${SUB_FMT}${DOT}${BG_FMT}${DOT}${SB}"

if [ "$COLS" -ge 120 ]; then
  # 宽屏：单行显示
  echo -e "${LINE1}${FG_GRAY}  │  ${R}${LINE2}"
elif [ "$COLS" -ge 80 ]; then
  # 中屏：带边框双行布局
  echo -e "${FG_GRAY}╭─${R} ${LINE1}"
  echo -e "${FG_GRAY}╰─${R}${LINE2}"
else
  # 窄屏：紧凑双行，最简装饰
  echo -e "${S}${M}"
  echo -e "${CTX}${DOT}${BG_FMT}"
fi
