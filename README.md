# Swift Notifications MCP Server

A native macOS CLI tool and MCP server that sends system notifications. Built with Swift using the [Model Context Protocol Swift SDK](https://github.com/modelcontextprotocol/swift-sdk).

## Tool

**`send_notification`** — Send a macOS notification with a title, subtitle, and body.

| Parameter  | Required | Description                                              |
| ---------- | -------- | -------------------------------------------------------- |
| `body`     | Yes      | The notification body text                               |
| `title`    | No       | The notification title (default: "Notification")         |
| `subtitle` | No       | The notification subtitle                                |
| `sound`    | No       | System sound name (e.g. Basso, Blow, Bottle,             |
|            |          | Frog, Funk, Glass, Hero, Morse, Ping, Pop, Purr, Sosumi, |
|            |          | Submarine, Tink). Omit for default sound.                |

## Requirements

- macOS 13+
- Swift 6.1+ (Required by the MCP SDK)

### Checking your Swift version

```bash
swift --version
```

If Swift is installed, you'll see output like `Swift version 6.1 ...`. If the command is not found, you need to install Xcode or the Command Line Tools.

### Installing Swift

Swift is bundled with Xcode and the Xcode Command Line Tools. On a fresh macOS install, run:

```bash
xcode-select --install
```

This installs the Command Line Tools, which include Swift, the compiler toolchain, and common Unix utilities. No full Xcode download is required.

If you already have Xcode installed from the App Store, Swift is included automatically — no extra steps needed.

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

## CLI Usage

You can also send a one-off notification directly:

```bash
.build/SwiftNotificationsMCP.app/Contents/MacOS/swift-notifications --notify "Title" "Body text" --sound Blow
```

## Claude Code Hooks

The `--notify` CLI mode pairs well with [Claude Code hooks](https://docs.anthropic.com/en/docs/claude-code/hooks) to get native macOS notifications when Claude needs your attention. Add the following to your settings file:

⚠️ Replace `/ABSOLUTE/PATH/TO/swift-notifications` with the actual path where you cloned the repo.

```json
{
  "hooks": {
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "/ABSOLUTE/PATH/TO/swift-notifications/.build/SwiftNotificationsMCP.app/Contents/MacOS/swift-notifications --notify 'Claude Code' 'Response complete' --sound Blow",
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
            "command": "/ABSOLUTE/PATH/TO/swift-notifications/.build/SwiftNotificationsMCP.app/Contents/MacOS/swift-notifications --notify 'Claude Code' 'Needs your attention' --sound Sosumi",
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
            "command": "/ABSOLUTE/PATH/TO/swift-notifications/.build/SwiftNotificationsMCP.app/Contents/MacOS/swift-notifications --notify 'Claude Code' 'Permission or answer required' --sound Sosumi",
            "timeout": 5,
            "async": true
          }
        ]
      }
    ]
  }
}
```

### Global vs local Claude settings

| File                          | Scope                                                 |
| ----------------------------- | ----------------------------------------------------- |
| `~/.claude/settings.json`     | Applies to all projects                               |
| `.claude/settings.local.json` | Applies to current project only, not committed to git |
| `.claude/settings.json`       | Applies to current project, shared via git            |

Hooks in global settings (`~/.claude/settings.json`) fire in every project — ideal for notifications. Project-local settings override or extend global ones for a specific repo.

## Setup as MCP Server

This tool can be used in any MCP-compatible host. The following sections show how to set it up in different hosts.

### Claude Desktop

Add to your `claude_desktop_config.json`:

```json
{
  "mcpServers": {
    "notifications": {
      "command": "/ABSOLUTE/PATH/TO/swift-notifications/.build/SwiftNotificationsMCP.app/Contents/MacOS/swift-notifications"
    }
  }
}
```

⚠️ Replace `/ABSOLUTE/PATH/TO/swift-notifications` with the actual path where you cloned the repo.

### Cursor

Add to `~/.cursor/mcp.json` (global) or `.cursor/mcp.json` (project-level):

```json
{
  "mcpServers": {
    "notifications": {
      "command": "/ABSOLUTE/PATH/TO/swift-notifications/.build/SwiftNotificationsMCP.app/Contents/MacOS/swift-notifications"
    }
  }
}
```

⚠️ Replace `/ABSOLUTE/PATH/TO/swift-notifications` with the actual path where you cloned the repo.

After saving, restart Cursor or reload the window. The server should appear under **Settings > MCP**.

Cursor doesn't have lifecycle hooks like Claude Code, so notifications won't fire automatically. To mimic that behavior, add a [Cursor rule](https://docs.cursor.com/context/rules) that instructs the agent to call `send_notification` at the right moments.

Create a file at `.cursor/rules/notifications.mdc` (project-level) or `~/.cursor/rules/notifications.mdc` (global):

```
---
description: Send macOS notifications when tasks complete or need attention
alwaysApply: true
---

You have access to the `send_notification` MCP tool. Use it to keep the user informed:

- When you finish a task or respond to a question, call `send_notification` with title "Cursor", body "Response complete", and sound "Blow".
- When you need user input, a decision, or clarification, call `send_notification` with title "Cursor", body "Needs your attention", and sound "Sosumi".
- When you encounter an error you cannot resolve, call `send_notification` with title "Cursor", body "Action required", and sound "Sosumi".

Always send the notification as the last step, after your response is ready.
```

### Windsurf

Add to `~/.codeium/windsurf/mcp_config.json`:

```json
{
  "mcpServers": {
    "notifications": {
      "command": "/ABSOLUTE/PATH/TO/swift-notifications/.build/SwiftNotificationsMCP.app/Contents/MacOS/swift-notifications"
    }
  }
}
```

⚠️ Replace `/ABSOLUTE/PATH/TO/swift-notifications` with the actual path where you cloned the repo.

After saving, restart Windsurf. The server should appear under **Windsurf Settings > Cascade > MCP**.

Windsurf doesn't have lifecycle hooks like Claude Code, so notifications won't fire automatically. To mimic that behavior, add a Windsurf rule that instructs the agent to call `send_notification` at the right moments.

Create a file at `.windsurf/rules/notifications.md` (project-level) or `~/.windsurf/rules/notifications.md` (global):

```
---
trigger: always
---

You have access to the `send_notification` MCP tool. Use it to keep the user informed:

- When you finish a task or respond to a question, call `send_notification` with title "Windsurf", body "Response complete", and sound "Blow".
- When you need user input, a decision, or clarification, call `send_notification` with title "Windsurf", body "Needs your attention", and sound "Sosumi".
- When you encounter an error you cannot resolve, call `send_notification` with title "Windsurf", body "Action required", and sound "Sosumi".

Always send the notification as the last step, after your response is ready.
```

### Other MCP Hosts

Any MCP-compatible host can use this server. Add the binary path to your host's MCP server configuration using the stdio transport. The config format is typically the same as above — only the file location differs per host.
