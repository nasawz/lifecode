#!/bin/bash

# Superthread Create Note API Script
# 用于在 Superthread 工作区中创建新笔记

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
TITLE=""
TRANSCRIPT=""
TRANSCRIPTS=""
USER_NOTES=""
IS_PUBLIC=false
OUTPUT_FORMAT="json"
VERBOSE=false
ATTENDEES=""
METADATA_DATE=""
METADATA_TIME=""

# 帮助信息
show_help() {
    cat << EOF
用法: $0 [选项]

选项:
    -t, --title TITLE           笔记标题 (必需)
    --transcript TRANSCRIPT     转录内容（字符串格式）
    --transcripts CONTENT       转录内容数组（会自动包装为数组格式）
    --user-notes NOTES          用户笔记内容（主要正文内容）
    --public                    设置为公开笔记
    --team-id TEAM_ID           指定团队ID (默认: 从配置文件读取)
    --attendees EMAIL:NAME      添加参与者，格式: email:name (可多次使用)
    --metadata-date DATE        元数据日期 (Unix时间戳)
    --metadata-time TIME        元数据时间 (Unix时间戳)
    -f, --format FORMAT         输出格式: json, pretty (默认: $OUTPUT_FORMAT)
    -v, --verbose               详细输出
    -h, --help                  显示此帮助信息

示例:
    $0 -t "我的笔记"                                    # 创建简单笔记
    $0 -t "会议笔记" --user-notes "这是会议的主要内容和讨论要点"  # 创建带正文的笔记
    $0 -t "会议记录" --transcript "会议转录内容"          # 创建带转录的笔记
    $0 -t "项目讨论" --transcripts "讨论内容详情"        # 创建带转录数组的笔记
    $0 -t "公开笔记" --user-notes "公开内容" --public    # 创建公开笔记
    $0 -t "团队会议" --user-notes "会议纪要" --attendees "john@example.com:John Doe"
EOF
}

# 解析命令行参数
while [[ $# -gt 0 ]]; do
    case $1 in
        -t|--title)
            TITLE="$2"
            shift 2
            ;;
        --transcript)
            TRANSCRIPT="$2"
            shift 2
            ;;
        --transcripts)
            TRANSCRIPTS="$2"
            shift 2
            ;;
        --user-notes)
            USER_NOTES="$2"
            shift 2
            ;;
        --public)
            IS_PUBLIC=true
            shift
            ;;
        --team-id)
            TEAM_ID="$2"
            shift 2
            ;;
        --attendees)
            if [[ -n "$ATTENDEES" ]]; then
                ATTENDEES="$ATTENDEES,$2"
            else
                ATTENDEES="$2"
            fi
            shift 2
            ;;
        --metadata-date)
            METADATA_DATE="$2"
            shift 2
            ;;
        --metadata-time)
            METADATA_TIME="$2"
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
if [[ -z "$TITLE" ]]; then
    echo "错误: 必须提供笔记标题 (-t 或 --title)"
    show_help
    exit 1
fi

# 构建 API URL
API_URL="${API_BASE_URL}/${TEAM_ID}/notes"

# 构建 JSON 请求体
JSON_DATA="{"
JSON_DATA="$JSON_DATA\"title\": \"$TITLE\""

if [[ -n "$TRANSCRIPT" ]]; then
    JSON_DATA="$JSON_DATA, \"transcript\": \"$TRANSCRIPT\""
fi

if [[ -n "$TRANSCRIPTS" ]]; then
    JSON_DATA="$JSON_DATA, \"transcripts\": [{\"content\": \"$TRANSCRIPTS\", \"source\": \"author\"}]"
fi

if [[ -n "$USER_NOTES" ]]; then
    JSON_DATA="$JSON_DATA, \"user_notes\": \"$USER_NOTES\""
fi

JSON_DATA="$JSON_DATA, \"is_public\": $IS_PUBLIC"

if [[ -n "$METADATA_DATE" ]]; then
    JSON_DATA="$JSON_DATA, \"metadata_date\": $METADATA_DATE"
fi

if [[ -n "$METADATA_TIME" ]]; then
    JSON_DATA="$JSON_DATA, \"metadata_time\": $METADATA_TIME"
fi

# 处理参与者
if [[ -n "$ATTENDEES" ]]; then
    JSON_DATA="$JSON_DATA, \"attendees\": ["
    IFS=',' read -ra ATTENDEE_ARRAY <<< "$ATTENDEES"
    FIRST=true
    for attendee in "${ATTENDEE_ARRAY[@]}"; do
        if [[ "$attendee" == *":"* ]]; then
            email="${attendee%:*}"
            name="${attendee#*:}"
            if [[ "$FIRST" == "true" ]]; then
                FIRST=false
            else
                JSON_DATA="$JSON_DATA, "
            fi
            JSON_DATA="$JSON_DATA{\"email\": \"$email\", \"name\": \"$name\"}"
        fi
    done
    JSON_DATA="$JSON_DATA]"
fi

JSON_DATA="$JSON_DATA}"

# 详细输出
if [[ "$VERBOSE" == "true" ]]; then
    echo "正在创建 Superthread 笔记..."
    echo "URL: $API_URL"
    echo "团队ID: $TEAM_ID"
    echo "笔记标题: $TITLE"
    echo "输出格式: $OUTPUT_FORMAT"
    echo "请求体: $JSON_DATA"
    echo ""
fi

# 执行 API 调用
RESPONSE=$(curl -s -w "\n%{http_code}" \
    -X POST \
    -H "Authorization: Bearer $API_TOKEN" \
    -H "Content-Type: application/json" \
    -d "$JSON_DATA" \
    "$API_URL")

# 分离响应内容和状态码
HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
RESPONSE_BODY=$(echo "$RESPONSE" | sed '$d')

# 检查 HTTP 状态码
if [[ "$HTTP_CODE" != "201" ]]; then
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
            "✅ 笔记创建成功!",
            "",
            "📝 笔记信息:",
            "  🆔 ID: \(.note.id)",
            "  📄 标题: \(.note.title)",
            "  👤 创建者: \(.note.user.source.email_addr // "未知")",
            "  📅 创建时间: \(.note.time_created | todate)",
            "  🔓 公开状态: \(if .note.is_public then "公开" else "私有" end)",
            "",
            "📊 内容统计:",
            "  🎤 转录数: \(.note.transcripts | length)",
            "  🤖 AI笔记数: \(.note.ai_notes | length)",
            "  👥 参与者数: \(.note.meeting_attendees | length)",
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
    echo "✅ 笔记创建完成"
fi
