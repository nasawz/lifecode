#!/bin/bash

# Superthread Update Card API Script
# 用于更新 Superthread 工作区中的卡片信息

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
CARD_ID=""
TITLE=""
BOARD_ID=""
LIST_ID=""
PROJECT_ID=""
SPRINT_ID=""
OWNER_ID=""
START_DATE=""
DUE_DATE=""
POSITION=""
PRIORITY=""
ESTIMATE=""
ARCHIVED=""
OUTPUT_FORMAT="json"
VERBOSE=false

# 帮助信息
show_help() {
    cat << EOF
用法: $0 [选项]

选项:
    -c, --card-id CARD_ID       卡片ID (必需)
    -t, --team-id TEAM_ID       指定团队ID (默认: $TEAM_ID)
    --title TITLE               更新卡片标题
    --board-id BOARD_ID         移动到指定看板
    --list-id LIST_ID           移动到指定列表
    --project-id PROJECT_ID     更新项目ID
    --sprint-id SPRINT_ID       更新冲刺ID
    --owner-id OWNER_ID         更新负责人
    --start-date DATE           更新开始日期 (Unix时间戳)
    --due-date DATE             更新截止日期 (Unix时间戳)
    --position POSITION         更新位置 (数字)
    --priority PRIORITY         更新优先级 (数字，1=最低优先级，数字越大优先级越高)
    --estimate ESTIMATE         更新工作量估算 (数字)
    --archived ARCHIVED         归档状态 (true/false)
    -f, --format FORMAT         输出格式: json, pretty (默认: $OUTPUT_FORMAT)
    -v, --verbose               详细输出
    -h, --help                  显示此帮助信息

示例:
    $0 -c "2700" --title "新标题"                       # 更新标题
    $0 -c "2700" --priority 4                           # 更新为紧急优先级
    $0 -c "2700" --title "新标题" --list-id "15"        # 更新多个字段
    $0 -c "2700" --priority 1 --due-date 1640995200     # 设置为最低优先级并添加截止日期
    $0 -c "2700" --list-id "15"                         # 移动到其他列表
    $0 -c "2700" --archived true                        # 归档卡片
    $0 -c "2700" -f pretty                              # 格式化输出

注意: API不支持直接更新卡片content字段，请使用其他方式编辑卡片内容
EOF
}

# 解析命令行参数
while [[ $# -gt 0 ]]; do
    case $1 in
        -c|--card-id)
            CARD_ID="$2"
            shift 2
            ;;
        -t|--team-id)
            TEAM_ID="$2"
            shift 2
            ;;
        --title)
            TITLE="$2"
            shift 2
            ;;
        --board-id)
            BOARD_ID="$2"
            shift 2
            ;;
        --list-id)
            LIST_ID="$2"
            shift 2
            ;;
        --project-id)
            PROJECT_ID="$2"
            shift 2
            ;;
        --sprint-id)
            SPRINT_ID="$2"
            shift 2
            ;;
        --owner-id)
            OWNER_ID="$2"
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
        --position)
            POSITION="$2"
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
        --archived)
            ARCHIVED="$2"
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
if [[ -z "$CARD_ID" ]]; then
    echo "错误: 必须提供卡片ID (-c 或 --card-id)"
    show_help
    exit 1
fi

# 检查是否提供了至少一个更新字段
if [[ -z "$TITLE" && -z "$BOARD_ID" && -z "$LIST_ID" && -z "$PROJECT_ID" && -z "$SPRINT_ID" && -z "$OWNER_ID" && -z "$START_DATE" && -z "$DUE_DATE" && -z "$POSITION" && -z "$PRIORITY" && -z "$ESTIMATE" && -z "$ARCHIVED" ]]; then
    echo "错误: 必须提供至少一个要更新的字段"
    show_help
    exit 1
fi

# 构建 API URL
API_URL="${API_BASE_URL}/${TEAM_ID}/cards/${CARD_ID}"

# 构建 JSON 请求体
JSON_DATA="{"
FIRST=true

if [[ -n "$TITLE" ]]; then
    if [[ "$FIRST" == "false" ]]; then
        JSON_DATA="$JSON_DATA, "
    fi
    JSON_DATA="$JSON_DATA\"title\": \"$TITLE\""
    FIRST=false
fi

if [[ -n "$BOARD_ID" ]]; then
    if [[ "$FIRST" == "false" ]]; then
        JSON_DATA="$JSON_DATA, "
    fi
    JSON_DATA="$JSON_DATA\"board_id\": \"$BOARD_ID\""
    FIRST=false
fi

if [[ -n "$LIST_ID" ]]; then
    if [[ "$FIRST" == "false" ]]; then
        JSON_DATA="$JSON_DATA, "
    fi
    JSON_DATA="$JSON_DATA\"list_id\": \"$LIST_ID\""
    FIRST=false
fi

if [[ -n "$PROJECT_ID" ]]; then
    if [[ "$FIRST" == "false" ]]; then
        JSON_DATA="$JSON_DATA, "
    fi
    JSON_DATA="$JSON_DATA\"project_id\": \"$PROJECT_ID\""
    FIRST=false
fi

if [[ -n "$SPRINT_ID" ]]; then
    if [[ "$FIRST" == "false" ]]; then
        JSON_DATA="$JSON_DATA, "
    fi
    JSON_DATA="$JSON_DATA\"sprint_id\": \"$SPRINT_ID\""
    FIRST=false
fi

if [[ -n "$OWNER_ID" ]]; then
    if [[ "$FIRST" == "false" ]]; then
        JSON_DATA="$JSON_DATA, "
    fi
    JSON_DATA="$JSON_DATA\"owner_id\": \"$OWNER_ID\""
    FIRST=false
fi

if [[ -n "$START_DATE" ]]; then
    if [[ "$FIRST" == "false" ]]; then
        JSON_DATA="$JSON_DATA, "
    fi
    JSON_DATA="$JSON_DATA\"start_date\": $START_DATE"
    FIRST=false
fi

if [[ -n "$DUE_DATE" ]]; then
    if [[ "$FIRST" == "false" ]]; then
        JSON_DATA="$JSON_DATA, "
    fi
    JSON_DATA="$JSON_DATA\"due_date\": $DUE_DATE"
    FIRST=false
fi

if [[ -n "$POSITION" ]]; then
    if [[ "$FIRST" == "false" ]]; then
        JSON_DATA="$JSON_DATA, "
    fi
    JSON_DATA="$JSON_DATA\"position\": $POSITION"
    FIRST=false
fi

if [[ -n "$PRIORITY" ]]; then
    if [[ "$FIRST" == "false" ]]; then
        JSON_DATA="$JSON_DATA, "
    fi
    JSON_DATA="$JSON_DATA\"priority\": $PRIORITY"
    FIRST=false
fi

if [[ -n "$ESTIMATE" ]]; then
    if [[ "$FIRST" == "false" ]]; then
        JSON_DATA="$JSON_DATA, "
    fi
    JSON_DATA="$JSON_DATA\"estimate\": $ESTIMATE"
    FIRST=false
fi

if [[ -n "$ARCHIVED" ]]; then
    if [[ "$FIRST" == "false" ]]; then
        JSON_DATA="$JSON_DATA, "
    fi
    JSON_DATA="$JSON_DATA\"archived\": $ARCHIVED"
    FIRST=false
fi

JSON_DATA="$JSON_DATA}"

# 详细输出
if [[ "$VERBOSE" == "true" ]]; then
    echo "正在更新 Superthread 卡片..."
    echo "URL: $API_URL"
    echo "团队ID: $TEAM_ID"
    echo "卡片ID: $CARD_ID"
    echo "输出格式: $OUTPUT_FORMAT"
    echo "请求体: $JSON_DATA"
    echo ""
fi

# 执行 API 调用
RESPONSE=$(curl -s -w "\n%{http_code}" \
    -X PATCH \
    -H "Authorization: Bearer $API_TOKEN" \
    -H "Content-Type: application/json" \
    -d "$JSON_DATA" \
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
            "✅ 卡片更新成功!",
            "",
            "🃏 更新后的卡片信息:",
            "====================",
            "",
            "🆔 ID: \(.card.id)",
            "📄 标题: \(.card.title)",
            "🎯 优先级: \(.card.priority // "无")",
            "👤 负责人: \(.card.owner_id // "未分配")",
            "📅 更新时间: \(.card.time_updated | todate)",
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
            if .card.completed_date and (.card.completed_date > 0) then
                "  ✅ 完成日期: \(.card.completed_date | todate)"
            else
                "  ✅ 完成日期: 未完成"
            end,
            "",
            if .card.estimate then
                "⏱️ 工作量估算: \(.card.estimate)"
            else
                "⏱️ 工作量估算: 未设置"
            end,
            "",
            if .card.archived then
                "📦 归档状态: 已归档 (归档于: \(.card.archived.time_archived | todate))"
            else
                "📦 归档状态: 活跃"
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
    echo "✅ 卡片更新完成"
fi