#!/bin/bash

# Superthread Delete Note API Script
# 用于删除 Superthread 工作区中的笔记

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
NOTE_IDS=""
CONFIRM=false
VERBOSE=false
FORCE=false

# 帮助信息
show_help() {
    cat << EOF
用法: $0 [选项]

选项:
    -n, --note-id NOTE_ID       笔记ID (必需，可多次使用)
    -t, --team-id TEAM_ID       指定团队ID (默认: $TEAM_ID)
    --confirm                   删除前显示笔记信息并要求确认
    --force                     强制删除，跳过所有确认
    -v, --verbose               详细输出
    -h, --help                  显示此帮助信息

示例:
    $0 -n "NOTE_ID"                                    # 删除单个笔记
    $0 -n "NOTE_ID1" -n "NOTE_ID2"                     # 删除多个笔记
    $0 -n "NOTE_ID" --confirm                          # 删除前确认
    $0 -n "NOTE_ID" --force                            # 强制删除
    $0 -n "NOTE_ID" -v                                 # 详细输出

⚠️  警告: 删除操作是永久性的，无法撤销！建议使用 --confirm 选项。
EOF
}

# 解析命令行参数
while [[ $# -gt 0 ]]; do
    case $1 in
        -n|--note-id)
            if [[ -n "$NOTE_IDS" ]]; then
                NOTE_IDS="$NOTE_IDS,$2"
            else
                NOTE_IDS="$2"
            fi
            shift 2
            ;;
        -t|--team-id)
            TEAM_ID="$2"
            shift 2
            ;;
        --confirm)
            CONFIRM=true
            shift
            ;;
        --force)
            FORCE=true
            shift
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
if [[ -z "$NOTE_IDS" ]]; then
    echo "错误: 必须提供至少一个笔记ID (-n 或 --note-id)"
    show_help
    exit 1
fi

# 将笔记ID字符串转换为数组
IFS=',' read -ra NOTE_ID_ARRAY <<< "$NOTE_IDS"

# 详细输出
if [[ "$VERBOSE" == "true" ]]; then
    echo "正在准备删除 Superthread 笔记..."
    echo "团队ID: $TEAM_ID"
    echo "笔记数量: ${#NOTE_ID_ARRAY[@]}"
    echo "笔记ID列表: ${NOTE_ID_ARRAY[*]}"
    echo ""
fi

# 如果启用确认模式，显示笔记信息
if [[ "$CONFIRM" == "true" && "$FORCE" == "false" ]]; then
    echo "🔍 正在获取笔记信息以供确认..."
    echo ""
    
    for note_id in "${NOTE_ID_ARRAY[@]}"; do
        echo "📝 笔记 ID: $note_id"
        
        # 获取笔记信息
        NOTE_INFO=$(curl -s \
            -H "Authorization: Bearer $API_TOKEN" \
            -H "Content-Type: application/json" \
            "${API_BASE_URL}/${TEAM_ID}/notes/${note_id}")
        
        if [[ $? -eq 0 ]]; then
            echo "$NOTE_INFO" | jq -r '
                if .note then
                    "  📄 标题: \(.note.title)",
                    "  📅 创建时间: \(.note.time_created | todate)",
                    "  👤 创建者: \(.note.user.source.email_addr // "未知")",
                    "  📝 内容预览: \(.note.user_notes // "无" | .[0:100])\(if (.note.user_notes // "" | length) > 100 then "..." else "" end)"
                else
                    "  ❌ 无法获取笔记信息（可能已被删除或无权限）"
                end
            ' 2>/dev/null || echo "  ❌ 无法解析笔记信息"
        else
            echo "  ❌ 无法连接到 API"
        fi
        echo ""
    done
    
    echo "⚠️  警告: 您即将永久删除 ${#NOTE_ID_ARRAY[@]} 个笔记，此操作无法撤销！"
    echo ""
    read -p "确认删除这些笔记吗？(输入 'yes' 确认): " confirmation
    
    if [[ "$confirmation" != "yes" ]]; then
        echo "❌ 删除操作已取消"
        exit 0
    fi
    echo ""
fi

# 执行删除操作
deleted_count=0
failed_count=0
failed_notes=()

for note_id in "${NOTE_ID_ARRAY[@]}"; do
    if [[ "$VERBOSE" == "true" ]]; then
        echo "🗑️  正在删除笔记: $note_id"
    fi
    
    # 构建 API URL
    API_URL="${API_BASE_URL}/${TEAM_ID}/notes/${note_id}"
    
    # 执行删除 API 调用
    RESPONSE=$(curl -s -w "\n%{http_code}" \
        -X DELETE \
        -H "Authorization: Bearer $API_TOKEN" \
        -H "Content-Type: application/json" \
        "$API_URL")
    
    # 分离响应内容和状态码
    HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
    RESPONSE_BODY=$(echo "$RESPONSE" | sed '$d')
    
    # 检查 HTTP 状态码
    if [[ "$HTTP_CODE" == "204" ]]; then
        echo "✅ 笔记删除成功: $note_id"
        ((deleted_count++))
    else
        echo "❌ 笔记删除失败: $note_id (HTTP $HTTP_CODE)"
        if [[ -n "$RESPONSE_BODY" ]]; then
            echo "   错误信息: $(echo "$RESPONSE_BODY" | jq -r '.error // .message // "未知错误"' 2>/dev/null || echo "$RESPONSE_BODY")"
        fi
        ((failed_count++))
        failed_notes+=("$note_id")
    fi
done

# 显示删除结果摘要
echo ""
echo "📊 删除操作完成"
echo "==============="
echo "✅ 成功删除: $deleted_count 个笔记"
echo "❌ 删除失败: $failed_count 个笔记"

if [[ $failed_count -gt 0 ]]; then
    echo "失败的笔记ID: ${failed_notes[*]}"
    exit 1
fi

# 详细输出完成信息
if [[ "$VERBOSE" == "true" ]]; then
    echo ""
    echo "🎉 所有删除操作完成"
fi
