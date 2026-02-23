import Cocoa
import UserNotifications
import MCP

// /Volumes/Data/Projects/Personal/MCP/swift-notifications/build.sh

/*
{
  "mcpServers": {
    "notifications": {
      "command": "/Volumes/Data/Projects/Personal/MCP/swift-notifications/.build/SwiftNotificationsMCP.app/Contents/MacOS/swift-notifications",
      "args": [],
      "env": {}
    }
  }
}
*/

/// Running mode: MCP server (default) or one-shot CLI notification
enum Mode {
    case mcp
    case notify(title: String, body: String, sound: String?)
}

func parseMode() -> Mode {
    let args = CommandLine.arguments
    guard let idx = args.firstIndex(of: "--notify"), idx + 2 < args.count else {
        return .mcp
    }
    var sound: String? = nil
    if let soundIdx = args.firstIndex(of: "--sound"), soundIdx + 1 < args.count {
        sound = args[soundIdx + 1]
    }
    return .notify(title: args[idx + 1], body: args[idx + 2], sound: sound)
}

let mode = parseMode()

class NotificationServer: NSObject, NSApplicationDelegate, UNUserNotificationCenterDelegate {

    func applicationDidFinishLaunching(_ notification: Foundation.Notification) {
        Task {
            switch mode {
            case .mcp:
                await startMCPServer()
            case .notify(let title, let body, let sound):
                let center = UNUserNotificationCenter.current()
                center.delegate = self
                do {
                    let granted = try await center.requestAuthorization(options: [.alert, .sound])
                    if !granted {
                        fputs("Warning: Notification permission denied\n", stderr)
                    }
                    try await Self.sendNotification(title: title, subtitle: nil, body: body, sound: sound)
                    try await Task.sleep(for: .seconds(1))
                } catch {
                    fputs("Notification error: \(error.localizedDescription)\n", stderr)
                }
                NSApplication.shared.terminate(nil)
            }
        }
    }

    private func startMCPServer() async {
        // Request notification permissions
        let center = UNUserNotificationCenter.current()
        center.delegate = self

        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound])
            if !granted {
                fputs("Warning: Notification permission denied\n", stderr)
            }
        } catch {
            fputs("Warning: Failed to request notification permission: \(error.localizedDescription)\n", stderr)
        }

        // Create MCP server
        let server = Server(
            name: "swift-notifications",
            version: "1.0.0",
            capabilities: .init(tools: .init())
        )

        // Register tools/list handler
        await server.withMethodHandler(ListTools.self) { _ in
            ListTools.Result(tools: [
                Tool(
                    name: "send_notification",
                    description: "Send a macOS notification",
                    inputSchema: [
                        "type": "object",
                        "properties": [
                            "title": [
                                "type": "string",
                                "description": "The notification title (default: \"Notification\")",
                            ],
                            "body": [
                                "type": "string",
                                "description": "The notification body text",
                            ],
                            "subtitle": [
                                "type": "string",
                                "description": "The notification subtitle",
                            ],
                            "sound": [
                                "type": "string",
                                "description": "The notification sound name (e.g. Basso, Blow, Bottle, Frog, Funk, Glass, Hero, Morse, Ping, Pop, Purr, Sosumi, Submarine, Tink). Omit for default sound.",
                            ],
                        ],
                        "required": ["body"],
                    ]
                ),
            ])
        }

        // Register tools/call handler
        await server.withMethodHandler(CallTool.self) { params in
            guard params.name == "send_notification" else {
                throw MCPError.invalidParams("Unknown tool: \(params.name)")
            }

            guard let body = params.arguments?["body"]?.stringValue, !body.isEmpty else {
                return CallTool.Result(
                    content: [.text("Missing required argument: body")],
                    isError: true
                )
            }

            let title = params.arguments?["title"]?.stringValue ?? "Notification"
            let subtitle = params.arguments?["subtitle"]?.stringValue
            let sound = params.arguments?["sound"]?.stringValue

            do {
                try await Self.sendNotification(title: title, subtitle: subtitle, body: body, sound: sound)
                return CallTool.Result(content: [.text("Notification sent successfully")])
            } catch {
                return CallTool.Result(
                    content: [.text("Failed to send notification: \(error.localizedDescription)")],
                    isError: true
                )
            }
        }

        // Start server on stdio transport
        do {
            let transport = StdioTransport()
            try await server.start(transport: transport)
            await server.waitUntilCompleted()
        } catch {
            fputs("MCP server error: \(error.localizedDescription)\n", stderr)
            await NSApplication.shared.terminate(nil)
        }
    }

    @MainActor
    private static func sendNotification(title: String, subtitle: String?, body: String, sound: String?) async throws {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        if let subtitle {
            content.subtitle = subtitle
        }
        content.sound = sound.map { UNNotificationSound(named: UNNotificationSoundName($0)) } ?? .default

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )

        try await UNUserNotificationCenter.current().add(request)
    }

    // MARK: - UNUserNotificationCenterDelegate

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound])
    }
}

// Main entry point
let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let delegate = NotificationServer()
app.delegate = delegate
app.run()
