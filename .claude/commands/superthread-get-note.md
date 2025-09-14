# Superthread Get Single Note

获取 Superthread 工作区中单个笔记的详细信息，包括完整的内容、转录、AI笔记和参与者信息。

## 使用方法
```bash
/superthread-get-note [选项]
```

## 选项
- `-n, --note-id NOTE_ID` 笔记ID (必需)
- `-t, --team-id TEAM_ID` 指定团队ID (默认: trtAYYES)
- `-f, --format FORMAT` 输出格式：json, pretty (默认: json)
- `-v, --verbose` 详细输出

## 示例
```bash
/superthread-get-note -n "842feb3a-991a-498f-9699-4134d1fbf150"              # 获取指定笔记
/superthread-get-note -n "842feb3a-991a-498f-9699-4134d1fbf150" -f pretty    # 格式化输出
/superthread-get-note -n "842feb3a-991a-498f-9699-4134d1fbf150" -t YOUR_TEAM_ID # 指定团队
/superthread-get-note -n "NOTE_ID" -v                                        # 详细输出
```

## 输出格式
- **json**: 原始 JSON 响应（适合程序处理）
- **pretty**: 格式化的中文输出，包含详细信息：
  - 📝 笔记基本信息（ID、标题、创建者、时间）
  - 📄 用户笔记内容
  - 🎤 转录内容和转录数组
  - 🤖 AI生成的笔记
  - 👥 会议参与者信息
  - 🔗 公开链接（如果有）

## 功能特点
- 获取笔记的完整详细信息
- 支持多种输出格式
- 显示所有内容类型（用户笔记、转录、AI笔记等）
- 完整的错误处理和状态反馈
- 中文界面，易于理解

该命令会调用 .claude/scripts/superthread-get-note.sh 脚本来执行 API 调用。
