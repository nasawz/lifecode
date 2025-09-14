# Superthread Delete Note

永久删除 Superthread 工作区中的笔记。此操作无法撤销，请谨慎使用。

## 使用方法
```bash
/superthread-delete-note [选项]
```

## 选项
- `-n, --note-id NOTE_ID` 笔记ID (必需，可多次使用)
- `-t, --team-id TEAM_ID` 指定团队ID (默认: trtAYYES)
- `--confirm` 删除前显示笔记信息并要求确认
- `--force` 强制删除，跳过所有确认
- `-v, --verbose` 详细输出

## 示例
```bash
/superthread-delete-note -n "NOTE_ID"                                    # 删除单个笔记
/superthread-delete-note -n "NOTE_ID1" -n "NOTE_ID2"                     # 删除多个笔记
/superthread-delete-note -n "NOTE_ID" --confirm                          # 删除前确认
/superthread-delete-note -n "NOTE_ID" --force                            # 强制删除
/superthread-delete-note -n "NOTE_ID" -v                                 # 详细输出
```

## 安全特性
- **确认模式**: 使用 `--confirm` 选项会在删除前显示笔记详情并要求确认
- **批量删除**: 支持一次删除多个笔记
- **详细反馈**: 显示每个删除操作的结果
- **错误处理**: 完整的错误检查和状态反馈

## ⚠️ 重要警告
- **删除操作是永久性的，无法撤销**
- 建议在删除前使用 `/superthread-get-note` 确认笔记内容
- 推荐使用 `--confirm` 选项以避免误删
- 只能删除当前用户有权限操作的笔记

该命令会调用 .claude/scripts/superthread-delete-note.sh 脚本来执行 API 调用。
