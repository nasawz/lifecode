# 安全配置说明

## 配置文件设置

本项目使用配置文件来管理敏感信息，确保API密钥等不会被提交到版本控制。

### 设置步骤

1. 复制配置模板文件：
```bash
cp .claude/config/superthread.conf.template .claude/config/superthread.conf
```

2. 编辑配置文件，填入你的实际API密钥和团队ID：
```bash
# 编辑配置文件
vim .claude/config/superthread.conf
```

3. 配置文件内容示例：
```bash
#!/bin/bash
# Superthread API 配置文件

# API 基础配置
API_BASE_URL="https://api.superthread.com/v1"
API_TOKEN="your-actual-api-token-here"
TEAM_ID="your-actual-team-id-here"
```

### 重要提醒

- ⚠️ **配置文件包含敏感信息**，不要将 `superthread.conf` 文件提交到版本控制
- ✅ 配置文件已在 `.gitignore` 中被忽略
- ✅ 只需要提交模板文件 `superthread.conf.template`
- 📝 其他开发者需要根据模板文件创建自己的配置文件

### 目录结构

```
.claude/
├── config/
│   ├── superthread.conf          # 实际配置文件（不提交到git）
│   └── superthread.conf.template # 模板文件（可提交到git）
├── scripts/
│   ├── superthread-create-card.sh
│   ├── superthread-create-note.sh
│   └── ... 其他脚本文件
└── README_SECURITY.md            # 本说明文件
```

所有脚本会自动从配置文件读取敏感信息，无需手动修改脚本代码。
