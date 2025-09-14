#!/bin/bash

# Superthread Get Card API Script
# 用于获取 Superthread 工作区中的单个卡片详情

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
OUTPUT_FORMAT="json"
VERBOSE=false

# 帮助信息
show_help() {
    cat << EOF
用法: $0 [选项]

选项:
    -c, --card-id CARD_ID       卡片ID (必需)
    -t, --team-id TEAM_ID       指定团队ID (默认: $TEAM_ID)
    -f, --format FORMAT         输出格式: json, pretty (默认: $OUTPUT_FORMAT)
    -v, --verbose               详细输出
    -h, --help                  显示此帮助信息

示例:
    $0 -c "2700"                        # 获取指定卡片
    $0 -c "2700" -f pretty              # 格式化输出
    $0 -c "2700" -t YOUR_TEAM_ID        # 指定团队
    $0 -c "2700" -v                     # 详细输出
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

# 构建 API URL
API_URL="${API_BASE_URL}/${TEAM_ID}/cards/${CARD_ID}"

# 详细输出
if [[ "$VERBOSE" == "true" ]]; then
    echo "正在获取 Superthread 卡片详情..."
    echo "URL: $API_URL"
    echo "团队ID: $TEAM_ID"
    echo "卡片ID: $CARD_ID"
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
            "🃏 卡片详情",
            "===========",
            "",
            "🆔 ID: \(.card.id)",
            "📄 标题: \(.card.title)",
            "📝 内容: \(.card.content // "无")",
            "📊 状态: \(.card.status // "无")",
            "🎯 优先级: \(.card.priority // "无")",
            "👤 创建者: \(.card.user.source.email_addr // "未知")",
            "👤 负责人: \(.card.owner_id // "未分配")",
            "📅 创建时间: \(.card.time_created | todate)",
            "🔄 更新时间: \(.card.time_updated | todate)",
            "",
            "📋 位置信息:",
            "  🏢 看板: \(.card.board_title // "未知") (ID: \(.card.board_id))",
            "  📝 列表: \(.card.list_title // "未知") (ID: \(.card.list_id))",
            "  🎨 列表颜色: \(.card.list_color // "无")",
            "  🔖 项目ID: \(.card.project_id)",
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
            "👥 成员 (\(.card.members | length) 人):",
            (.card.members[] | "  • \(.user_id) - \(.role) (分配于: \(.assigned_date | todate))"),
            "",
            "📋 清单 (\(.card.checklists | length) 个):",
            (.card.checklists[] | 
                "  ✓ \(.title)",
                "     📝 描述: \(.content // "无")",
                "     📊 项目数: \(.items | length)",
                (.items[] | "       • \(if .checked then "✅" else "☐" end) \(.title)")
            ),
            "",
            "🔗 关联关系:",
            if .card.parent_card then
                "  👆 父卡片: \(.card.parent_card.title) (ID: \(.card.parent_card.card_id))"
            else
                "  👆 父卡片: 无"
            end,
            "  👇 子卡片 (\(.card.child_cards | length) 个):",
            (.card.child_cards[] | "    • \(.title) (ID: \(.card_id)) - \(.status // "无状态")"),
            "  🔗 关联卡片 (\(.card.linked_cards | length) 个):",
            (.card.linked_cards[] | "    • \(.title) (ID: \(.card_id)) - \(.linked_card_type // "未知类型")"),
            "",
            "🏷️ 标签 (\(.card.tags | length) 个):",
            (.card.tags[] | "  • \(.name) (\(.color))"),
            "",
            "📊 统计信息:",
            "  💬 评论数: \(.card.total_comments // 0)",
            "  📎 文件数: \(.card.total_files // 0)",
            "  👁️ 正在关注: \(if .card.is_watching then "是" else "否" end)",
            "  ⭐ 已收藏: \(if .card.is_bookmarked then "是" else "否" end)",
            if .card.estimate then
                "  ⏱️ 工作量估算: \(.card.estimate)"
            else
                "  ⏱️ 工作量估算: 未设置"
            end,
            "",
            if .card.archived then
                "📦 归档状态: 已归档 (归档于: \(.card.archived.time_archived | todate))"
            else
                "📦 归档状态: 活跃"
            end,
            "",
            if .card.epic then
                "🎯 所属史诗: \(.card.epic.title) (ID: \(.card.epic.id))"
            else
                "🎯 所属史诗: 无"
            end,
            "",
            "🔗 外部链接 (\(if .card.external_links then (.card.external_links | length) else 0 end) 个):",
            (if .card.external_links then
                (.card.external_links[] | 
                    if .type == "github_pull_request" then
                        "  • GitHub PR #\(.github_pull_request.number): \(.github_pull_request.title)"
                    else
                        "  • \(.type)"
                    end
                )
            else
                empty
            end)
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
    echo "✅ 卡片详情获取完成"
fi
