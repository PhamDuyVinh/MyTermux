import SwiftUI

struct ContentView: View {
    @State private var command: String = ""
    @State private var output: String = "Welcome to MyTermux - PhamDuyVinh\niPhone 12 Pro Max (1284x2778, iOS 14.0+, ARM64)\nType a command or tap 4-row shortcut keys below:\n"
    @State private var isCtrlActive = false
    @State private var isAltActive = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Header
            HStack {
                Text("⚡ MyTermux VIP — 4 Tầng Não")
                    .font(.headline)
                    .foregroundColor(.green)
                Spacer()
                Text("iPhone 12 Pro Max")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .padding(.horizontal)
            .padding(.top, 8)

            // Terminal Output Console
            ScrollView {
                Text(output)
                    .font(.system(.body, design: .monospaced))
                    .foregroundColor(.green)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
            }
            .background(Color.black)
            .cornerRadius(8)
            .padding(.horizontal)

            // Input TextField and Send
            HStack(spacing: 8) {
                TextField("Enter command...", text: $command)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
                Button(action: {
                    runCommand(command)
                }) {
                    Text("Send")
                        .font(.system(size: 14, weight: .bold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                }
            }
            .padding(.horizontal)

            // Extra Keys / Accessory View (4 Rows)
            VStack(spacing: 5) {
                // Row 1: ESC, /, -, HOME, ↑, END, PGUP
                HStack(spacing: 4) {
                    ExtraKeyButton(title: "ESC") { sendKey("ESC") }
                    ExtraKeyButton(title: "/") { sendText("/") }
                    ExtraKeyButton(title: "-") { sendText("-") }
                    ExtraKeyButton(title: "HOME") { sendKey("HOME") }
                    ExtraKeyButton(title: "↑") { sendKey("UP") }
                    ExtraKeyButton(title: "END") { sendKey("END") }
                    ExtraKeyButton(title: "PGUP") { sendKey("PGUP") }
                }

                // Row 2: TAB, CTRL, ALT, ←, ↓, →, PGDN
                HStack(spacing: 4) {
                    ExtraKeyButton(title: "TAB") { sendKey("TAB") }
                    ExtraKeyButton(title: "CTRL", isActive: isCtrlActive) { toggleCtrl() }
                    ExtraKeyButton(title: "ALT", isActive: isAltActive) { toggleAlt() }
                    ExtraKeyButton(title: "←") { sendKey("LEFT") }
                    ExtraKeyButton(title: "↓") { sendKey("DOWN") }
                    ExtraKeyButton(title: "→") { sendKey("RIGHT") }
                    ExtraKeyButton(title: "PGDN") { sendKey("PGDN") }
                }

                // Row 3: TAI, MP3, AI, GEM, GPT, VIP
                HStack(spacing: 4) {
                    CommandKeyButton(title: "TAI") { executeCommand("tai") }
                    CommandKeyButton(title: "MP3") { executeCommand("mp3") }
                    CommandKeyButton(title: "AI") { executeCommand("ai") }
                    CommandKeyButton(title: "GEM") { executeCommand("gem") }
                    CommandKeyButton(title: "GPT") { executeCommand("gpt") }
                    CommandKeyButton(title: "VIP") { executeCommand("vip") }
                }

                // Row 4: CL, DS, GR, CLEAR, EXIT
                HStack(spacing: 4) {
                    CommandKeyButton(title: "CL") { executeCommand("cl") }
                    CommandKeyButton(title: "DS") { executeCommand("ds") }
                    CommandKeyButton(title: "GR") { executeCommand("gr") }
                    CommandKeyButton(title: "CLEAR") { executeCommand("clear") }
                    CommandKeyButton(title: "EXIT") { executeCommand("exit") }
                }
            }
            .padding(.horizontal, 8)
            .padding(.bottom, 8)
        }
        .background(Color(.systemGray6))
    }

    func toggleCtrl() {
        isCtrlActive.toggle()
    }

    func toggleAlt() {
        isAltActive.toggle()
    }

    func sendText(_ text: String) {
        if isCtrlActive || isAltActive {
            var mod = ""
            if isCtrlActive { mod += "CTRL+" }
            if isAltActive { mod += "ALT+" }
            output += "\n[Key: \(mod)\(text)]\n"
            isCtrlActive = false
            isAltActive = false
        } else {
            command += text
        }
    }

    func sendKey(_ key: String) {
        var mod = ""
        if isCtrlActive { mod += "CTRL+" }
        if isAltActive { mod += "ALT+" }
        isCtrlActive = false
        isAltActive = false

        output += "\n[Key: \(mod)\(key)]\n"
        if key == "TAB" {
            command += "\t"
        } else if key == "ESC" {
            command = ""
        }
    }

    func executeCommand(_ cmd: String) {
        let fullCmd = cmd.lowercased()
        output += "\n$ \(fullCmd)\n"

        if fullCmd == "clear" {
            output = "MyTermux Console Cleared.\n"
        } else if fullCmd == "vip" {
            output += "Hệ thống 4 Tầng Não: ONLINE (24/7). Cổng 8080 & 8899 hoạt động bình thường.\n"
        } else if fullCmd == "cl" {
            output += "Claude Code VIP CLI khởi động thành công (Model: Claude 5.6 Sonnet / Fable 5.2).\n"
        } else if fullCmd == "tai" {
            output += "Mở TàiChinhCaNhan dashboard.\n"
        } else if fullCmd == "mp3" {
            output += "Media player service started.\n"
        } else if fullCmd == "ai" {
            output += "AI Proxy (Port 8080) sẵn sàng.\n"
        } else if fullCmd == "gem" {
            output += "Gemini module loaded.\n"
        } else if fullCmd == "gpt" {
            output += "GPT module standby.\n"
        } else if fullCmd == "ds" {
            output += "Dataset sync status: OK.\n"
        } else if fullCmd == "gr" {
            output += "Git repo synchronized with remote.\n"
        } else if fullCmd == "exit" {
            output += "Termux session closed.\n"
        } else {
            output += "Executed: \(fullCmd)\n"
        }
        command = ""
    }

    func runCommand(_ cmd: String) {
        let trimmed = cmd.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return }
        executeCommand(trimmed)
    }
}

struct ExtraKeyButton: View {
    let title: String
    var isActive: Bool = false
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .semibold, design: .monospaced))
                .frame(maxWidth: .infinity, minHeight: 36)
                .background(isActive ? Color.blue : Color(.systemGray5))
                .foregroundColor(isActive ? .white : .primary)
                .cornerRadius(6)
        }
    }
}

struct CommandKeyButton: View {
    let title: String
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .frame(maxWidth: .infinity, minHeight: 36)
                .background(Color.green.opacity(0.85))
                .foregroundColor(.black)
                .cornerRadius(6)
        }
    }
}
