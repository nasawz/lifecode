#!/bin/bash

# Superthread Get Board API Script
# 用于获取 Superthread 工作区中的单个看板详情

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
BOARD_ID="3"
OUTPUT_FORMAT="json"
VERBOSE=false

# 帮助信息
show_help() {
    cat << EOF
用法: $0 [选项]

选项:
    -b, --board-id BOARD_ID     看板ID (默认: $BOARD_ID)
    -t, --team-id TEAM_ID       指定团队ID (默认: $TEAM_ID)
    -f, --format FORMAT         输出格式: json, pretty (默认: $OUTPUT_FORMAT)
    -v, --verbose               详细输出
    -h, --help                  显示此帮助信息

示例:
    $0                                      # 获取默认看板 (ID: $BOARD_ID)
    $0 -b "24"                              # 获取指定看板
    $0 -f pretty                            # 格式化输出默认看板
    $0 -b "24" -f pretty                    # 格式化输出指定看板
    $0 -t YOUR_TEAM_ID                      # 指定团队获取默认看板
    $0 -v                                   # 详细输出
EOF
}

# 解析命令行参数
while [[ $# -gt 0 ]]; do
    case $1 in
        -b|--board-id)
            BOARD_ID="$2"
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

# BOARD_ID 现在有默认值，无需检查必需参数

# 构建 API URL
API_URL="${API_BASE_URL}/${TEAM_ID}/boards/${BOARD_ID}"

# 详细输出
if [[ "$VERBOSE" == "true" ]]; then
    echo "正在获取 Superthread 看板详情..."
    echo "URL: $API_URL"
    echo "团队ID: $TEAM_ID"
    echo "看板ID: $BOARD_ID"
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
            "📋 看板详情",
            "===========",
            "",
            "🆔 ID: \(.board.id)",
            "📄 标题: \(.board.title)",
            "📝 描述: \(.board.content // "无")",
            "🎨 图标: \(.board.icon // "无")",
            "🎨 颜色: \(.board.color // "无")",
            "👤 创建者: \(.board.user.source.email_addr // "未知")",
            "📅 创建时间: \(.board.time_created | todate)",
            "🔄 更新时间: \(.board.time_updated | todate)",
            "🔖 项目ID: \(.board.project_id)",
            "👁️ 正在关注: \(if .board.is_watching then "是" else "否" end)",
            "⭐ 已收藏: \(if .board.is_bookmarked then "是" else "否" end)",
            "📐 布局: \(.board.layout // "默认")",
            "",
            "👥 看板成员 (\(.board.members | length) 人):",
            (.board.members[] | "  • \(.user_id) - \(.role) (分配于: \(.assigned_date | todate))"),
            "",
            "📋 列表 (\(.board.lists | length) 个):",
            (.board.lists[] | 
                "  📝 \(.title) (ID: \(.id))",
                "     💳 卡片数: \(.total_cards)",
                "     🏷️ 行为: \(.behavior // "默认")",
                "     📝 描述: \(.content // "无")",
                if .cards and (.cards | length > 0) then
                    "     🃏 卡片:",
                    (.cards[] | "       • \(.title) (状态: \(.status // "无"))")
                else
                    "     🃏 卡片: 无"
                end,
                ""
            ),
            "🏷️ 标签 (\(.board.tags | length) 个):",
            (.board.tags[] | "  • \(.name) (\(.color)) - \(.total_cards) 张卡片"),
            "",
            if .board.archived then
                "📦 归档状态: 已归档 (归档于: \(.board.archived.time_archived | todate))"
            else
                "📦 归档状态: 活跃"
            end,
            "",
            if .board.email then
                "📧 邮箱设置: \(.board.email.email) (\(if .board.email.active then "活跃" else "非活跃" end))"
            else
                "📧 邮箱设置: 未配置"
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
    echo "✅ 看板详情获取完成"
fi
