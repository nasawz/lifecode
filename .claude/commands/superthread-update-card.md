# Superthread Update Card

更新 Superthread 工作区中卡片的信息，支持修改标题、内容、状态、优先级等多种属性。

## 使用方法
```bash
/superthread-update-card [选项]
```

## 选项
- `-c, --card-id CARD_ID` 卡片ID (必需)
- `-t, --team-id TEAM_ID` 指定团队ID (默认: trtAYYES)
- `--title TITLE` 更新卡片标题
- `--board-id BOARD_ID` 移动到指定看板
- `--list-id LIST_ID` 移动到指定列表
- `--project-id PROJECT_ID` 更新项目ID
- `--sprint-id SPRINT_ID` 更新冲刺ID
- `--owner-id OWNER_ID` 更新负责人
- `--start-date DATE` 更新开始日期 (Unix时间戳)
- `--due-date DATE` 更新截止日期 (Unix时间戳)
- `--position POSITION` 更新位置 (数字)
- `--priority PRIORITY` 更新优先级 (数字)
- `--estimate ESTIMATE` 更新工作量估算 (数字)
- `--archived ARCHIVED` 归档状态 (true/false)
- `-f, --format FORMAT` 输出格式：json, pretty (默认: json)
- `-v, --verbose` 详细输出

## 示例
```bash
/superthread-update-card -c "2700" --title "新标题"                       # 更新标题
/superthread-update-card -c "2700" --priority 1                           # 更新优先级
/superthread-update-card -c "2700" --title "新标题" --list-id "15"        # 更新多个字段
/superthread-update-card -c "2700" --priority 1 --due-date 1640995200     # 设置优先级和截止日期
/superthread-update-card -c "2700" --list-id "15"                         # 移动到其他列表
/superthread-update-card -c "2700" --archived true                        # 归档卡片
/superthread-update-card -c "2700" -f pretty                              # 格式化输出
```

## 输出格式
- **json**: 原始 JSON 响应（适合程序处理）
- **pretty**: 格式化的中文输出，显示更新后的卡片信息：
  - ✅ 更新成功确认
  - 🃏 更新后的卡片基本信息
  - 📋 位置信息（看板、列表）
  - 📅 时间信息（更新时间、日期设置）
  - ⏱️ 工作量估算信息

## 功能特点
- 支持部分更新，只需提供要修改的字段
- 灵活的属性更新（标题、优先级、位置、日期等）
- 支持卡片在看板和列表间移动
- 支持日期管理（开始日期、截止日期）
- 支持负责人分配和工作量估算
- 支持归档/取消归档操作
- 支持项目和冲刺管理
- 多种输出格式
- 完整的错误处理和验证
- 中文界面，易于理解

## 重要限制
- **不支持直接更新卡片content字段**：API不支持通过PATCH请求更新卡片内容，请使用Superthread界面或其他方式编辑卡片内容

## 归档操作
- `--archived true` - 归档卡片（其他更改将被忽略）
- `--archived false` - 取消归档卡片（其他更改将被忽略）

该命令会调用 .claude/scripts/superthread-update-card.sh 脚本来执行 API 调用。
