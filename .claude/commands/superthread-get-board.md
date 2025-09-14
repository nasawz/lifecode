# Superthread Get Board

获取 Superthread 工作区中单个看板的详细信息，包括完整的列表、卡片、成员和设置信息。

## 使用方法
```bash
/superthread-get-board [选项]
```

## 选项
- `-b, --board-id BOARD_ID` 看板ID (默认: 3)
- `-t, --team-id TEAM_ID` 指定团队ID (默认: trtAYYES)
- `-f, --format FORMAT` 输出格式：json, pretty (默认: json)
- `-v, --verbose` 详细输出

## 示例
```bash
/superthread-get-board                                      # 获取默认看板 (ID: 3)
/superthread-get-board -b "24"                              # 获取指定看板
/superthread-get-board -f pretty                            # 格式化输出默认看板
/superthread-get-board -b "24" -f pretty                    # 格式化输出指定看板
/superthread-get-board -t YOUR_TEAM_ID                      # 指定团队获取默认看板
/superthread-get-board -v                                   # 详细输出
```

## 输出格式
- **json**: 原始 JSON 响应（适合程序处理）
- **pretty**: 格式化的中文输出，包含详细信息：
  - 📋 看板基本信息（ID、标题、描述、创建者、时间）
  - 👥 看板成员和权限信息
  - 📋 列表信息和卡片数量
  - 🃏 卡片详细信息（如果有）
  - 🏷️ 标签信息
  - 📦 归档状态
  - 📧 邮箱设置

## 功能特点
- 获取看板的完整详细信息
- 支持多种输出格式
- 显示完整的层级结构（看板 -> 列表 -> 卡片）
- 显示成员和权限信息
- 完整的错误处理和状态反馈
- 中文界面，易于理解

该命令会调用 .claude/scripts/superthread-get-board.sh 脚本来执行 API 调用。
