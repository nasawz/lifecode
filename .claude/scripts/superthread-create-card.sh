#!/bin/bash

# Superthread Create Card API Script
# 用于在 Superthread 工作区中创建新的卡片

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
CONTENT=""
LIST_ID=""
BOARD_ID=""
SPRINT_ID=""
PROJECT_ID=""
OWNER_ID=""
MEMBERS=""
PRIORITY=""
ESTIMATE=""
START_DATE=""
DUE_DATE=""
PARENT_CARD_ID=""
EPIC_ID=""
STATUS=""
SCHEMA="1"
OUTPUT_FORMAT="json"
VERBOSE=false

# 帮助信息
show_help() {
    cat << EOF
用法: $0 [选项]

选项:
    -t, --team-id TEAM_ID           指定团队ID (默认: 从配置文件读取)
    --title TITLE                   卡片标题 (必需)
    --content CONTENT               卡片内容/描述 (最大102400字符)
    --list-id LIST_ID               列表ID (必需)
    --board-id BOARD_ID             看板ID (必需，或使用sprint-id)
    --sprint-id SPRINT_ID           冲刺ID (可替代board-id)
    --project-id PROJECT_ID         项目ID
    --owner-id OWNER_ID             负责人用户ID
    --members MEMBERS               成员列表 (格式: user_id1:role1,user_id2:role2)
    --priority PRIORITY             优先级 (数字，1=最低优先级，数字越大优先级越高)
    --estimate ESTIMATE             工作量估算 (数字)
    --start-date DATE               开始日期 (Unix时间戳)
    --due-date DATE                 截止日期 (Unix时间戳)
    --parent-card-id PARENT_ID      父卡片ID
    --epic-id EPIC_ID               史诗ID
    --status STATUS                 卡片状态 (committed, started, completed, cancelled)
    --schema SCHEMA                 模式版本 (默认: $SCHEMA)
    -f, --format FORMAT             输出格式: json, pretty (默认: $OUTPUT_FORMAT)
    -v, --verbose                   详细输出
    -h, --help                      显示此帮助信息

示例:
    $0 --title "新任务" --list-id "12" --board-id "3"                                    # 创建基本卡片
    $0 --title "详细任务" --content "任务描述" --list-id "12" --board-id "3"                # 创建带内容的卡片
    $0 --title "团队任务" --list-id "12" --board-id "3" --owner-id "USER_ID" --priority 3  # 创建中等优先级卡片
    $0 --title "项目任务" --list-id "12" --project-id "2" --board-id "3" --status "started" # 创建项目卡片
    $0 --title "子任务" --list-id "12" --board-id "3" --parent-card-id "22"               # 创建子卡片
    $0 --title "新任务" --list-id "12" --board-id "3" -f pretty                          # 格式化输出

注意: title、list-id 和 board-id（或sprint-id）是必需字段
EOF
}

# 解析命令行参数
while [[ $# -gt 0 ]]; do
    case $1 in
        -t|--team-id)
            TEAM_ID="$2"
            shift 2
            ;;
        --title)
            TITLE="$2"
            shift 2
            ;;
        --content)
            CONTENT="$2"
            shift 2
            ;;
        --list-id)
            LIST_ID="$2"
            shift 2
            ;;
        --board-id)
            BOARD_ID="$2"
            shift 2
            ;;
        --sprint-id)
            SPRINT_ID="$2"
            shift 2
            ;;
        --project-id)
            PROJECT_ID="$2"
            shift 2
            ;;
        --owner-id)
            OWNER_ID="$2"
            shift 2
            ;;
        --members)
            MEMBERS="$2"
            shift 2
            ;;
        --priority)
            PRIORITY="$2"
            shift 2
            ;;
        --estimate)
            ESTIMATE="$2"
            shift 2
            ;;
        --start-date)
            START_DATE="$2"
            shift 2
            ;;
        --due-date)
            DUE_DATE="$2"
            shift 2
            ;;
        --parent-card-id)
            PARENT_CARD_ID="$2"
            shift 2
            ;;
        --epic-id)
            EPIC_ID="$2"
            shift 2
            ;;
        --status)
            STATUS="$2"
            shift 2
            ;;
        --schema)
            SCHEMA="$2"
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
    echo "错误: 必须提供卡片标题 (--title)"
    show_help
    exit 1
fi

if [[ -z "$LIST_ID" ]]; then
    echo "错误: 必须提供列表ID (--list-id)"
    show_help
    exit 1
fi

if [[ -z "$BOARD_ID" && -z "$SPRINT_ID" ]]; then
    echo "错误: 必须提供看板ID (--board-id) 或冲刺ID (--sprint-id)"
    show_help
    exit 1
fi

# 构建 API URL
API_URL="${API_BASE_URL}/${TEAM_ID}/cards"

# 构建 JSON 请求体
JSON_DATA="{"
FIRST=true

# 必需字段
JSON_DATA="$JSON_DATA\"title\": \"$TITLE\""
FIRST=false

JSON_DATA="$JSON_DATA, \"list_id\": \"$LIST_ID\""

if [[ -n "$BOARD_ID" ]]; then
    JSON_DATA="$JSON_DATA, \"board_id\": \"$BOARD_ID\""
fi

if [[ -n "$SPRINT_ID" ]]; then
    JSON_DATA="$JSON_DATA, \"sprint_id\": \"$SPRINT_ID\""
fi

# 可选字段
if [[ -n "$CONTENT" ]]; then
    JSON_DATA="$JSON_DATA, \"content\": \"$CONTENT\""
fi

if [[ -n "$SCHEMA" ]]; then
    JSON_DATA="$JSON_DATA, \"schema\": $SCHEMA"
fi

if [[ -n "$PROJECT_ID" ]]; then
    JSON_DATA="$JSON_DATA, \"project_id\": \"$PROJECT_ID\""
fi

if [[ -n "$OWNER_ID" ]]; then
    JSON_DATA="$JSON_DATA, \"owner_id\": \"$OWNER_ID\""
fi

if [[ -n "$PRIORITY" ]]; then
    JSON_DATA="$JSON_DATA, \"priority\": $PRIORITY"
fi

if [[ -n "$ESTIMATE" ]]; then
    JSON_DATA="$JSON_DATA, \"estimate\": $ESTIMATE"
fi

if [[ -n "$START_DATE" ]]; then
    JSON_DATA="$JSON_DATA, \"start_date\": $START_DATE"
fi

if [[ -n "$DUE_DATE" ]]; then
    JSON_DATA="$JSON_DATA, \"due_date\": $DUE_DATE"
fi

if [[ -n "$PARENT_CARD_ID" ]]; then
    JSON_DATA="$JSON_DATA, \"parent_card_id\": \"$PARENT_CARD_ID\""
fi

if [[ -n "$EPIC_ID" ]]; then
    JSON_DATA="$JSON_DATA, \"epic_id\": \"$EPIC_ID\""
fi

if [[ -n "$STATUS" ]]; then
    JSON_DATA="$JSON_DATA, \"status\": \"$STATUS\""
fi

# 处理成员数组
if [[ -n "$MEMBERS" ]]; then
    JSON_DATA="$JSON_DATA, \"members\": ["
    MEMBER_FIRST=true
    IFS=',' read -ra MEMBER_ARRAY <<< "$MEMBERS"
    for member in "${MEMBER_ARRAY[@]}"; do
        IFS=':' read -ra MEMBER_PARTS <<< "$member"
        if [[ ${#MEMBER_PARTS[@]} -eq 2 ]]; then
            if [[ "$MEMBER_FIRST" == "false" ]]; then
                JSON_DATA="$JSON_DATA, "
            fi
            JSON_DATA="$JSON_DATA{\"user_id\": \"${MEMBER_PARTS[0]}\", \"role\": \"${MEMBER_PARTS[1]}\"}"
            MEMBER_FIRST=false
        fi
    done
    JSON_DATA="$JSON_DATA]"
fi

JSON_DATA="$JSON_DATA}"

# 详细输出
if [[ "$VERBOSE" == "true" ]]; then
    echo "正在创建 Superthread 卡片..."
    echo "URL: $API_URL"
    echo "团队ID: $TEAM_ID"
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
if [[ "$HTTP_CODE" != "200" && "$HTTP_CODE" != "201" ]]; then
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
            "✅ 卡片创建成功!",
            "",
            "🃏 新创建的卡片信息:",
            "===================",
            "",
            "🆔 ID: \(.card.id)",
            "📄 标题: \(.card.title)",
            "📝 内容: \(.card.content // "无")",
            "📊 状态: \(.card.status // "无")",
            "🎯 优先级: \(.card.priority // "无")",
            "👤 负责人: \(.card.owner_id // "未分配")",
            "👤 创建者: \(.card.user.source.email_addr // "未知")",
            "📅 创建时间: \(.card.time_created | todate)",
            "",
            "📋 位置信息:",
            "  🏢 看板: \(.card.board_title // "未知") (ID: \(.card.board_id))",
            "  📝 列表: \(.card.list_title // "未知") (ID: \(.card.list_id))",
            if .card.project_id then
                "  🔖 项目ID: \(.card.project_id)"
            else
                empty
            end,
            if .card.sprint_id then
                "  🏃 冲刺ID: \(.card.sprint_id)"
            else
                empty
            end,
            "",
            "📅 时间信息:",
            if .card.start_date and (.card.start_date > 0) then
                "  🚀 开始日期: \(.card.start_date | todate)"
            else
                "  🚀 开始日期: 未设置"
            end,
            if .card.due_date and (.card.due_date > 0) then
                "  ⏰ 截止日期: \(.card.due_date | todate)"
            else
                "  ⏰ 截止日期: 未设置"
            end,
            "",
            "👥 成员 (\(.card.members | length) 人):",
            (.card.members[] | "  • \(.user_id) - \(.role)"),
            "",
            if .card.estimate then
                "⏱️ 工作量估算: \(.card.estimate)"
            else
                "⏱️ 工作量估算: 未设置"
            end,
            "",
            if .card.parent_card then
                "👆 父卡片: \(.card.parent_card.title) (ID: \(.card.parent_card.card_id))"
            else
                "👆 父卡片: 无"
            end,
            "",
            if .card.epic then
                "🎯 所属史诗: \(.card.epic.title) (ID: \(.card.epic.id))"
            else
                "🎯 所属史诗: 无"
            end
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
    echo "✅ 卡片创建完成"
fi
