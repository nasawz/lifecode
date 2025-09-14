#!/bin/bash

# Superthread Get Single Note API Script
# 用于获取 Superthread 工作区中的单个笔记详情

# 配置文件路径
CONFIG_DIR="$(dirname "$(dirname "$0")")/config"
CONFIG_FILE="$CONFIG_DIR/superthread.conf"

# 检查配置文件是否存在
if [[ ! -f "$CONFIG_FILE" ]]; then
    echo "错误: 配置文件不存在: $CONFIG_FILE"
    echo "请根据 $CONFIG_DIR/superthread.conf.template 创建配置文件"
    exit 1
fi

# 加载配置
source "$CONFIG_FILE"

# 默认参数
NOTE_ID=""
OUTPUT_FORMAT="json"
VERBOSE=false

# 帮助信息
show_help() {
    cat << EOF
用法: $0 [选项]

选项:
    -n, --note-id NOTE_ID       笔记ID (必需)
    -t, --team-id TEAM_ID       指定团队ID (默认: $TEAM_ID)
    -f, --format FORMAT         输出格式: json, pretty (默认: $OUTPUT_FORMAT)
    -v, --verbose               详细输出
    -h, --help                  显示此帮助信息

示例:
    $0 -n "842feb3a-991a-498f-9699-4134d1fbf150"              # 获取指定笔记
    $0 -n "842feb3a-991a-498f-9699-4134d1fbf150" -f pretty    # 格式化输出
EOF
}

# 解析命令行参数
while [[ $# -gt 0 ]]; do
    case $1 in
        -n|--note-id)
            NOTE_ID="$2"
            shift 2
            ;;
        -t|--team-id)
            TEAM_ID="$2"
            shift 2
            ;;
        -f|--format)
            OUTPUT_FORMAT="$2"
            shift 2
            ;;
        -v|--verbose)
            VERBOSE=true
            shift
            ;;
        -h|--help)
            show_help
            exit 0
            ;;
        *)
            echo "未知选项: $1"
            show_help
            exit 1
            ;;
    esac
done

# 检查必需参数
if [[ -z "$NOTE_ID" ]]; then
    echo "错误: 必须提供笔记ID (-n 或 --note-id)"
    show_help
    exit 1
fi

# 构建 API URL
API_URL="${API_BASE_URL}/${TEAM_ID}/notes/${NOTE_ID}"

# 详细输出
if [[ "$VERBOSE" == "true" ]]; then
    echo "正在获取 Superthread 笔记详情..."
    echo "URL: $API_URL"
    echo "团队ID: $TEAM_ID"
    echo "笔记ID: $NOTE_ID"
    echo "输出格式: $OUTPUT_FORMAT"
    echo ""
fi

# 执行 API 调用
RESPONSE=$(curl -s -w "\n%{http_code}" \
    -H "Authorization: Bearer $API_TOKEN" \
    -H "Content-Type: application/json" \
    "$API_URL")

# 分离响应内容和状态码
HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
RESPONSE_BODY=$(echo "$RESPONSE" | sed '$d')

# 检查 HTTP 状态码
if [[ "$HTTP_CODE" != "200" ]]; then
    echo "错误: API 调用失败 (HTTP $HTTP_CODE)"
    echo "$RESPONSE_BODY" | jq -r '.error // .message // "未知错误"' 2>/dev/null || echo "$RESPONSE_BODY"
    exit 1
fi

# 根据输出格式处理响应
case "$OUTPUT_FORMAT" in
    "json")
        echo "$RESPONSE_BODY" | jq .
        ;;
    "pretty")
        echo "$RESPONSE_BODY" | jq -r '
            "📝 笔记详情",
            "===========",
            "",
            "🆔 ID: \(.note.id)",
            "📄 标题: \(.note.title)",
            "👤 创建者: \(.note.user.source.email_addr // "未知")",
            "📅 创建时间: \(.note.time_created | todate)",
            "🔄 更新时间: \(.note.time_updated | todate)",
            "🔓 公开状态: \(if .note.is_public then "公开" else "私有" end)",
            "",
            "📝 内容:",
            "--------",
            if .note.user_notes and (.note.user_notes | length > 0) then
                "👤 用户笔记: \(.note.user_notes)"
            else
                "👤 用户笔记: 无"
            end,
            "",
            if .note.transcript and (.note.transcript | length > 0) then
                "🎤 转录内容: \(.note.transcript)"
            else
                "🎤 转录内容: 无"
            end,
            "",
            "📊 转录数组 (\(.note.transcripts | length) 条):",
            (.note.transcripts[] | "  • \(.content) (来源: \(.source))"),
            "",
            "🤖 AI笔记 (\(.note.ai_notes | length) 条):",
            (.note.ai_notes[] | "  • \(.title): \(.content)"),
            "",
            "👥 参与者 (\(.note.meeting_attendees | length) 人):",
            (.note.meeting_attendees[] | "  • \(.name) (\(.email))"),
            "",
            if .note.public_settings.url then "🔗 公开链接: \(.note.public_settings.url)" else "" end
        '
        ;;
    *)
        echo "不支持的输出格式: $OUTPUT_FORMAT"
        exit 1
        ;;
esac

# 详细输出完成信息
if [[ "$VERBOSE" == "true" ]]; then
    echo ""
    echo "✅ 笔记详情获取完成"
fi
