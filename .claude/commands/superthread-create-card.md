# Superthread Create Card

在 Superthread 工作区中创建新的卡片，支持设置标题、内容、位置、优先级、成员等多种属性。

## 使用方法
```bash
/superthread-create-card [选项]
```

## 选项
- `-t, --team-id TEAM_ID` 指定团队ID (默认: trtAYYES)
- `--title TITLE` 卡片标题 (必需)
- `--content CONTENT` 卡片内容/描述 (最大102400字符)
- `--list-id LIST_ID` 列表ID (必需)
- `--board-id BOARD_ID` 看板ID (必需，或使用sprint-id)
- `--sprint-id SPRINT_ID` 冲刺ID (可替代board-id)
- `--project-id PROJECT_ID` 项目ID
- `--owner-id OWNER_ID` 负责人用户ID
- `--members MEMBERS` 成员列表 (格式: user_id1:role1,user_id2:role2)
- `--priority PRIORITY` 优先级 (数字)
- `--estimate ESTIMATE` 工作量估算 (数字)
- `--start-date DATE` 开始日期 (Unix时间戳)
- `--due-date DATE` 截止日期 (Unix时间戳)
- `--parent-card-id PARENT_ID` 父卡片ID
- `--epic-id EPIC_ID` 史诗ID
- `--status STATUS` 卡片状态 (committed, started, completed, cancelled)
- `--schema SCHEMA` 模式版本 (默认: 1)
- `-f, --format FORMAT` 输出格式：json, pretty (默认: json)
- `-v, --verbose` 详细输出

## 示例
```bash
/superthread-create-card --title "新任务" --list-id "12" --board-id "3"                                    # 创建基本卡片
/superthread-create-card --title "详细任务" --content "任务描述" --list-id "12" --board-id "3"                # 创建带内容的卡片
/superthread-create-card --title "团队任务" --list-id "12" --board-id "3" --owner-id "USER_ID" --priority 1  # 创建带负责人的卡片
/superthread-create-card --title "项目任务" --list-id "12" --project-id "2" --board-id "3" --status "started" # 创建项目卡片
/superthread-create-card --title "子任务" --list-id "12" --board-id "3" --parent-card-id "22"               # 创建子卡片
/superthread-create-card --title "新任务" --list-id "12" --board-id "3" -f pretty                          # 格式化输出
```

## 输出格式
- **json**: 原始 JSON 响应（适合程序处理）
- **pretty**: 格式化的中文输出，显示创建的卡片信息：
  - ✅ 创建成功确认
  - 🃏 新创建的卡片基本信息
  - 📋 位置信息（看板、列表、项目）
  - 📅 时间信息（创建时间、日期设置）
  - 👥 成员信息
  - 🔗 关联关系（父卡片、史诗）

## 功能特点
- 支持创建各种类型的卡片（基本、项目、子卡片等）
- 完整的内容支持，最大102400字符
- 灵活的位置设置（看板或冲刺）
- 支持分配负责人和团队成员
- 支持设置优先级和工作量估算
- 支持设置开始和截止日期
- 支持建立父子卡片关系
- 支持关联史诗和项目
- 多种输出格式
- 完整的错误处理和验证
- 中文界面，易于理解

## 必需字段
- `--title`: 卡片标题
- `--list-id`: 卡片所在列表的ID
- `--board-id` 或 `--sprint-id`: 必须提供其中一个来指定卡片位置

## 成员格式
成员列表使用特殊格式：`user_id1:role1,user_id2:role2`

示例：
```bash
--members "user123:admin,user456:member"
```

## 状态值
- `committed` - 已承诺
- `started` - 已开始
- `completed` - 已完成
- `cancelled` - 已取消

该命令会调用 .claude/scripts/superthread-create-card.sh 脚本来执行 API 调用。
