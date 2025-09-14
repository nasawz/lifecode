# Superthread Get Card

获取 Superthread 工作区中单个卡片的详细信息，包括完整的内容、状态、成员、清单、关联关系等信息。

## 使用方法
```bash
/superthread-get-card [选项]
```

## 选项
- `-c, --card-id CARD_ID` 卡片ID (必需)
- `-t, --team-id TEAM_ID` 指定团队ID (默认: trtAYYES)
- `-f, --format FORMAT` 输出格式：json, pretty (默认: json)
- `-v, --verbose` 详细输出

## 示例
```bash
/superthread-get-card -c "2700"                        # 获取指定卡片
/superthread-get-card -c "2700" -f pretty              # 格式化输出
/superthread-get-card -c "2700" -t YOUR_TEAM_ID        # 指定团队
/superthread-get-card -c "2700" -v                     # 详细输出
```

## 输出格式
- **json**: 原始 JSON 响应（适合程序处理）
- **pretty**: 格式化的中文输出，包含详细信息：
  - 🃏 卡片基本信息（ID、标题、内容、状态、优先级）
  - 📋 位置信息（看板、列表、项目）
  - 📅 时间信息（创建、更新、开始、截止、完成日期）
  - 👥 成员信息和权限
  - 📋 清单和清单项详情
  - 🔗 关联关系（父子卡片、关联卡片）
  - 🏷️ 标签信息
  - 📊 统计信息（评论数、文件数、关注状态等）
  - 🎯 史诗信息
  - 🔗 外部链接（如 GitHub PR）

## 功能特点
- 获取卡片的完整详细信息
- 支持多种输出格式
- 显示卡片在看板中的位置和上下文
- 展示所有关联关系和层级结构
- 完整的错误处理和状态反馈
- 中文界面，易于理解

该命令会调用 .claude/scripts/superthread-get-card.sh 脚本来执行 API 调用。
