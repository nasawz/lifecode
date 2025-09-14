# Superthread Notes

获取 Superthread 工作区中的所有笔记，支持多种输出格式和选项。

## 使用方法
```bash
/superthread-notes [选项]
```

## 选项
- `-f, --format FORMAT` 输出格式：json, pretty, summary (默认: json)
- `-c, --count COUNT` 返回的最大项目数 (默认: 50)
- `-t, --team-id TEAM_ID` 指定团队ID (默认: trtAYYES)
- `-r, --cursor CURSOR` 分页游标
- `-v, --verbose` 详细输出

## 示例
```bash
/superthread-notes                    # 获取默认工作区的笔记
/superthread-notes -f pretty          # 格式化输出
/superthread-notes -f summary         # 仅显示摘要
/superthread-notes -c 100             # 获取100条笔记
/superthread-notes -t YOUR_TEAM_ID    # 指定特定团队
```

## 输出格式
- **json**: 原始 JSON 响应（适合程序处理）
- **pretty**: 格式化的中文输出，包含详细信息
- **summary**: 简洁的摘要信息

该命令会调用 .claude/scripts/superthread-get-notes.sh 脚本来执行 API 调用。