# Swift Notifications MCP Server

A native macOS MCP server that sends system notifications. Built with Swift using the [Model Context Protocol Swift SDK](https://github.com/modelcontextprotocol/swift-sdk).

## Tool

**`send_notification`** — Send a macOS notification with a title, subtitle, and body.

| Parameter  | Required | Description                                      |
| ---------- | -------- | ------------------------------------------------ |
| `body`     | Yes      | The notification body text                       |
| `title`    | No       | The notification title (default: "Notification") |
| `subtitle` | No       | The notification subtitle                        |

## Requirements

- macOS 13+
- Swift 6.1+ (Required by the MCP SDK)

## Building

```bash
git clone https://github.com/YOUR_USERNAME/swift-notifications.git
cd swift-notifications
chmod +x build.sh
./build.sh
```

This builds a release binary, wraps it in a `.app` bundle (required for notification permissions), and code-signs it.

The built binary will be at:

```
.build/SwiftNotificationsMCP.app/Contents/MacOS/swift-notifications
```

## Setup with Claude

> Replace `/ABSOLUTE/PATH/TO/swift-notifications` with the actual path where you cloned the repo.

## Claude Code Hooks

The `--notify` CLI mode pairs well with [Claude Code hooks](https://docs.anthropic.com/en/docs/claude-code/hooks) to get native macOS notifications when Claude needs your attention. Add the following to your settings file:

```json
{
  "hooks": {
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "/ABSOLUTE/PATH/TO/swift-notifications/.build/SwiftNotificationsMCP.app/Contents/MacOS/swift-notifications --notify 'Claude Code' 'Response complete'",
            "timeout": 5,
            "async": true
          }
        ]
      }
    ],
    "Notification": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "/ABSOLUTE/PATH/TO/swift-notifications/.build/SwiftNotificationsMCP.app/Contents/MacOS/swift-notifications --notify 'Claude Code' 'Needs your attention'",
            "timeout": 5,
            "async": true
          }
        ]
      }
    ],
    "PermissionRequest": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "/ABSOLUTE/PATH/TO/swift-notifications/.build/SwiftNotificationsMCP.app/Contents/MacOS/swift-notifications --notify 'Claude Code' 'Permission or answer required'",
            "timeout": 5,
            "async": true
          }
        ]
      }
    ]
  }
}
```

### Global vs local settings

| File                          | Scope                                                 |
| ----------------------------- | ----------------------------------------------------- |
| `~/.claude/settings.json`     | Applies to all projects                               |
| `.claude/settings.local.json` | Applies to current project only, not committed to git |
| `.claude/settings.json`       | Applies to current project, shared via git            |

Hooks in global settings (`~/.claude/settings.json`) fire in every project — ideal for notifications. Project-local settings override or extend global ones for a specific repo.

## CLI Usage

You can also send a one-off notification directly:

```bash
.build/SwiftNotificationsMCP.app/Contents/MacOS/swift-notifications --notify "Title" "Body text"
```

## Setup with Claude as MCP Server

This part is optional. You can use the tool directly without setting up Claude as an MCP server.

> Replace `/ABSOLUTE/PATH/TO/swift-notifications` with the actual path where you cloned the repo.

### Claude Code (all projects)

```bash
claude mcp add --scope user notifications /ABSOLUTE/PATH/TO/swift-notifications/.build/SwiftNotificationsMCP.app/Contents/MacOS/swift-notifications
```

### Claude Code (current project only)

```bash
claude mcp add notifications /ABSOLUTE/PATH/TO/swift-notifications/.build/SwiftNotificationsMCP.app/Contents/MacOS/swift-notifications
```

### Claude Desktop & Other MCP Hosts

Add to your `claude_desktop_config.json` or equivalent MCP server configuration:

```json
{
  "mcpServers": {
    "notifications": {
      "command": "/ABSOLUTE/PATH/TO/swift-notifications/.build/SwiftNotificationsMCP.app/Contents/MacOS/swift-notifications"
    }
  }
}
```
