import SwiftUI

struct ContentView: View {
    @State private var command: String = ""
    @State private var output: String = "Welcome to MyTermux - PhamDuyVinh\niPhone 12 Pro Max (iOS 14.0+, ARM64)\nType a command or tap quick actions below:\n"

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("⚡ MyTermux VIP")
                    .font(.headline)
                    .foregroundColor(.green)
                Spacer()
                Text("iOS 14.0+ / arm64")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .padding()
            .background(Color.black.opacity(0.8))

            ScrollView {
                Text(output)
                    .font(.system(.body, design: .monospaced))
                    .foregroundColor(.green)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
            }
            .background(Color.black)
            .cornerRadius(8)

            HStack {
                TextField("Enter command...", text: $command)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .autocapitalization(.none)
                Button(action: {
                    runCommand()
                }) {
                    Text("Send")
                        .padding(.horizontal)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                }
            }
            .padding(.horizontal)

            HStack(spacing: 10) {
                Button("Status") { output += "\n$ status\nSystem 4-Layer Brain: ONLINE (24/7)\n" }
                Button("Backup") { output += "\n$ backup\nBackup ZIP created successfully.\n" }
                Button("Clear") { output = "MyTermux Console Cleared.\n" }
            }
            .padding()
        }
        .background(Color(.systemGray6))
    }

    func runCommand() {
        let cmd = command.trimmingCharacters(in: .whitespacesAndNewlines)
        if cmd.isEmpty { return }
        output += "\n$ \(cmd)\n"
        if cmd == "status" {
            output += "Uptime 100%, Cổng 8080 & 8899 Active.\n"
        } else if cmd == "help" {
            output += "Commands: status, backup, clear, vip\n"
        } else {
            output += "Executed: \(cmd) [OK]\n"
        }
        command = ""
    }
}
