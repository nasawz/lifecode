# Superthread Create Note

在 Superthread 工作区中创建新笔记，支持多种内容类型和配置选项。

## 使用方法
```bash
/superthread-create-note [选项]
```

## 选项
- `-t, --title TITLE` 笔记标题 (必需)
- `--transcript TRANSCRIPT` 转录内容
- `--user-notes NOTES` 用户笔记内容
- `--public` 设置为公开笔记
- `--team-id TEAM_ID` 指定团队ID (默认: trtAYYES)
- `--attendees EMAIL:NAME` 添加参与者，格式: email:name (可多次使用)
- `--metadata-date DATE` 元数据日期 (Unix时间戳)
- `--metadata-time TIME` 元数据时间 (Unix时间戳)
- `-f, --format FORMAT` 输出格式：json, pretty (默认: json)
- `-v, --verbose` 详细输出

## 示例
```bash
/superthread-create-note -t "我的笔记"                                    # 创建简单笔记
/superthread-create-note -t "会议笔记" --user-notes "这是会议的主要内容和讨论要点"  # 创建带正文的笔记
/superthread-create-note -t "会议记录" --transcript "会议转录内容"          # 创建带转录的笔记
/superthread-create-note -t "项目讨论" --transcripts "讨论内容详情"        # 创建带转录数组的笔记
/superthread-create-note -t "公开笔记" --user-notes "公开内容" --public    # 创建公开笔记
/superthread-create-note -t "团队会议" --user-notes "会议纪要" --attendees "john@example.com:John Doe"
/superthread-create-note -t "综合笔记" --user-notes "主要内容" --transcript "转录" --transcripts "数组转录" --attendees "test@example.com:测试用户" -f pretty
```

## 输出格式
- **json**: 原始 JSON 响应（适合程序处理）
- **pretty**: 格式化的中文输出，包含创建成功信息和笔记详情

该命令会调用 .claude/scripts/superthread-create-note.sh 脚本来执行 API 调用。
