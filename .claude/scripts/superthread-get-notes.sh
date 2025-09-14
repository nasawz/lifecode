#!/bin/bash

# Superthread Get Notes API Script
# 用于获取 Superthread 工作区中的所有笔记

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
COUNT=50
CURSOR=""
OUTPUT_FORMAT="json"
VERBOSE=false

# 帮助信息
show_help() {
    cat << EOF
用法: $0 [选项]

选项:
    -t, --team-id TEAM_ID       指定团队ID (默认: $TEAM_ID)
    -c, --count COUNT          返回的最大项目数 (默认: $COUNT)
    -r, --cursor CURSOR        分页游标
    -f, --format FORMAT        输出格式: json, pretty, summary (默认: $OUTPUT_FORMAT)
    -v, --verbose              详细输出
    -h, --help                 显示此帮助信息

示例:
    $0                         # 获取默认工作区的笔记
    $0 -c 100                  # 获取100条笔记
    $0 -f pretty               # 格式化输出
    $0 -f summary              # 仅显示摘要信息
EOF
}

# 解析命令行参数
while [[ $# -gt 0 ]]; do
    case $1 in
        -t|--team-id)
            TEAM_ID="$2"
            shift 2
            ;;
        -c|--count)
            COUNT="$2"
            shift 2
            ;;
        -r|--cursor)
            CURSOR="$2"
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

# 构建 API URL
API_URL="${API_BASE_URL}/${TEAM_ID}/notes"

# 构建查询参数
QUERY_PARAMS=""
if [[ -n "$COUNT" ]]; then
    QUERY_PARAMS="count=$COUNT"
fi
if [[ -n "$CURSOR" ]]; then
    if [[ -n "$QUERY_PARAMS" ]]; then
        QUERY_PARAMS="${QUERY_PARAMS}&cursor=$CURSOR"
    else
        QUERY_PARAMS="cursor=$CURSOR"
    fi
fi

if [[ -n "$QUERY_PARAMS" ]]; then
    API_URL="${API_URL}?${QUERY_PARAMS}"
fi

# 详细输出
if [[ "$VERBOSE" == "true" ]]; then
    echo "正在调用 Superthread API..."
    echo "URL: $API_URL"
    echo "团队ID: $TEAM_ID"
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
            "📝 笔记总数: \(.count)",
            "🔄 分页游标: \(.cursor // "无")",
            "",
            "📋 笔记列表:",
            (.notes[] | 
                "  📄 \(.title // "无标题") (ID: \(.id))",
                "     👤 创建者: \(.user.source.email_addr // "未知")",
                "     📅 创建时间: \(.time_created | todate)",
                "     📝 AI笔记数: \(.ai_notes | length)",
                "     🎤 转录数: \(.transcripts | length)",
                ""
            )
        '
        ;;
    "summary")
        echo "$RESPONSE_BODY" | jq -r '
            "📊 Superthread 笔记摘要",
            "========================",
            "📝 总笔记数: \(.count)",
            "🔄 当前页游标: \(.cursor // "无")",
            "",
            "📋 笔记概览:",
            (.notes[] | "  • \(.title // "无标题") - \(.time_created | todate)")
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
    echo "✅ API 调用完成"
fi
