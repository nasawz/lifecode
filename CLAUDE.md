# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is currently an empty project directory with basic Claude Code configuration. The repository appears to be set up for future development but contains no main source code yet.

## Available Tools and Commands

### Superthread API Integration
This repository includes configured Superthread API integrations for managing notes and boards:

**Available Commands:**

**Notes:**
- `/superthread-notes` - Get notes from Superthread workspace
- `/superthread-get-note` - Get single note details from Superthread workspace
- `/superthread-create-note` - Create new notes in Superthread workspace
- `/superthread-delete-note` - Delete notes from Superthread workspace

**Boards:**
- `/superthread-get-board` - Get board details from Superthread workspace

**Cards:**
- `/superthread-get-card` - Get card details from Superthread workspace
- `/superthread-create-card` - Create new cards in Superthread workspace
- `/superthread-update-card` - Update card information in Superthread workspace

**Get Notes Usage:**
```bash
/superthread-notes                    # Get default workspace notes
/superthread-notes -f pretty          # Formatted output
/superthread-notes -f summary         # Summary only
/superthread-notes -c 100             # Get 100 notes
/superthread-notes -t TEAM_ID         # Specify team ID
```

**Create Note Usage:**
```bash
/superthread-create-note -t "Note Title"                    # Create simple note
/superthread-create-note -t "Meeting Notes" --transcript "Content"  # With transcript
/superthread-create-note -t "Public Note" --public         # Public note
/superthread-create-note -t "Team Meeting" --attendees "email:name" # With attendees
```

**Get Single Note Usage:**
```bash
/superthread-get-note -n "NOTE_ID"                         # Get single note details
/superthread-get-note -n "NOTE_ID" -f pretty              # Formatted output
/superthread-get-note -n "NOTE_ID" -t TEAM_ID             # Specify team ID
```

**Delete Note Usage:**
```bash
/superthread-delete-note -n "NOTE_ID"                      # Delete single note
/superthread-delete-note -n "NOTE_ID" --confirm            # Delete with confirmation
/superthread-delete-note -n "ID1" -n "ID2"                 # Delete multiple notes
/superthread-delete-note -n "NOTE_ID" --force              # Force delete (skip confirmation)
```

**Get Board Usage:**
```bash
/superthread-get-board                                      # Get default board (ID: 3)
/superthread-get-board -b "BOARD_ID"                       # Get specific board
/superthread-get-board -f pretty                           # Formatted output (default board)
/superthread-get-board -b "BOARD_ID" -f pretty             # Formatted output (specific board)
/superthread-get-board -t TEAM_ID                          # Specify team ID (default board)
/superthread-get-board -v                                  # Verbose output
```

**Get Card Usage:**
```bash
/superthread-get-card -c "CARD_ID"                         # Get card details
/superthread-get-card -c "CARD_ID" -f pretty               # Formatted output
/superthread-get-card -c "CARD_ID" -t TEAM_ID              # Specify team ID
/superthread-get-card -c "CARD_ID" -v                      # Verbose output
```

**Create Card Usage:**
```bash
/superthread-create-card --title "New Task" --list-id "12" --board-id "3"          # Create basic card
/superthread-create-card --title "Detailed Task" --content "Description" --list-id "12" --board-id "3"  # With content
/superthread-create-card --title "Team Task" --list-id "12" --board-id "3" --owner-id "USER_ID" --priority 1  # With owner
/superthread-create-card --title "Sub Task" --list-id "12" --board-id "3" --parent-card-id "22"  # Child card
/superthread-create-card --title "New Task" --list-id "12" --board-id "3" -f pretty  # Formatted output
```

**Update Card Usage:**
```bash
/superthread-update-card -c "CARD_ID" --title "New Title"              # Update title
/superthread-update-card -c "CARD_ID" --priority 1                     # Update priority
/superthread-update-card -c "CARD_ID" --title "Title" --list-id "15"   # Update multiple fields
/superthread-update-card -c "CARD_ID" --priority 1 --list-id "15"      # Update priority and move
/superthread-update-card -c "CARD_ID" --archived true                  # Archive card
/superthread-update-card -c "CARD_ID" -f pretty                        # Formatted output
```

**Script Locations:** 

**Notes Scripts:**
- `.claude/scripts/superthread-get-notes.sh`
- `.claude/scripts/superthread-get-note.sh`
- `.claude/scripts/superthread-create-note.sh`
- `.claude/scripts/superthread-delete-note.sh`

**Boards Scripts:**
- `.claude/scripts/superthread-get-board.sh`

**Cards Scripts:**
- `.claude/scripts/superthread-get-card.sh`
- `.claude/scripts/superthread-create-card.sh`
- `.claude/scripts/superthread-update-card.sh`

**Features:**

**Notes Features:**
- **Get Notes**: Multiple output formats, pagination, error handling, single note details
- **Get Single Note**: Detailed view of individual notes with formatted output
- **Create Notes**: Flexible content creation, public/private settings, attendee management
- **Delete Notes**: Safe deletion with confirmation, batch operations, permanent removal

**Boards Features:**
- **Get Board**: Complete board details with lists, cards, members, and settings
- **Hierarchical Display**: Shows board → lists → cards structure
- **Member Management**: View board members and their roles
- **Rich Metadata**: Icons, colors, tags, and configuration details

**Cards Features:**
- **Get Card**: Detailed card information with content, status, relationships
- **Create Card**: Full card creation with content, members, priorities, and relationships
- **Update Card**: Flexible card updates (title, priority, position, dates, archiving)
- **Content Support**: Create cards with rich content (up to 102400 characters)
- **Relationship Management**: View and create parent/child cards and linked cards
- **Position Management**: Move cards between boards, lists, and projects
- **Member Management**: Assign owners and team members during creation
- **Archive Management**: Archive/unarchive cards with special handling
- **Rich Details**: Checklists, members, tags, external links, and more
- **API Limitations**: Content editing only supported during creation, not updates

**Common Features:**
- Chinese interface with formatted output
- Pre-configured API token and default team ID
- Complete error handling and validation
- Multiple output formats (JSON and pretty-printed)
- ⚠️ **Safety**: Delete operations are permanent and cannot be undone

## Development Setup

This is a new project directory. You may need to initialize it with your preferred framework or language before adding source code.

## Configuration

The `.claude/settings.local.json` file currently only allows bash find operations. Additional permissions may be needed as the project grows.

<command-message>superthread-get-note is running…</command-message>
<command-name>/superthread-get-note</command-name>

# Superthread Get Single Note

获取 Superthread 工作区中单个笔记的详细信息。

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
```

## 输出格式
- **json**: 原始 JSON 响应（适合程序处理）
- **pretty**: 格式化的中文输出，包含笔记详情、创建者、内容、参与者等信息

该命令会调用 .claude/scripts/superthread-get-note.sh 脚本来执行 API 调用。