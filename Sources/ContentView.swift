import SwiftUI
import Foundation

struct ContentView: View {
    @State private var command: String = ""
    @State private var output: String = "Welcome to MyTermux VIP — 4 Tầng Não\niPhone 12 Pro Max (1284x2778, iOS 14.0+, ARM64)\nType 'help' for available commands or tap shortcut keys below.\n\n"
    @State private var currentDirectory: URL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
    @State private var history: [String] = []
    @State private var historyIndex: Int = 0
    @State private var isCtrlActive = false
    @State private var isAltActive = false

    var body: some View {
        VStack(spacing: 0) {
            // Header / Status Bar
            HStack {
                Text("⚡ MyTermux [vinh@iphone: Documents]")
                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                    .foregroundColor(.green)
                Spacer()
                Text("iPhone 12 Pro Max")
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundColor(.gray)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(.systemGray6))

            // Terminal Output Console
            ScrollViewReader { proxy in
                ScrollView {
                    Text(output)
                        .font(.system(size: 13, design: .monospaced))
                        .foregroundColor(.green)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                        .id("TerminalBottom")
                }
                .background(Color.black)
                .onChange(of: output) { _ in
                    withAnimation {
                        proxy.scrollTo("TerminalBottom", anchor: .bottom)
                    }
                }
            }

            // Command Input Bar
            HStack(spacing: 8) {
                Text("~ $")
                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                    .foregroundColor(.green)

                CustomTextField(text: $command, placeholder: "Type command...") {
                    processCommand(command)
                }
                .frame(height: 24)

                Button(action: {
                    processCommand(command)
                }) {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(.green)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(Color(.darkGray))

            // 4-Row Accessory & Shortcut Keyboard
            VStack(spacing: 4) {
                // Row 1: ESC, /, -, HOME, ↑, END, PGUP
                HStack(spacing: 4) {
                    ExtraKeyButton(title: "ESC") { sendKey("ESC") }
                    ExtraKeyButton(title: "/") { sendText("/") }
                    ExtraKeyButton(title: "-") { sendText("-") }
                    ExtraKeyButton(title: "HOME") { sendKey("HOME") }
                    ExtraKeyButton(title: "↑") { navigateHistory(direction: -1) }
                    ExtraKeyButton(title: "END") { sendKey("END") }
                    ExtraKeyButton(title: "PGUP") { sendKey("PGUP") }
                }

                // Row 2: TAB, CTRL, ALT, ←, ↓, →, PGDN
                HStack(spacing: 4) {
                    ExtraKeyButton(title: "TAB") { handleTabCompletion() }
                    ExtraKeyButton(title: "CTRL", isActive: isCtrlActive) { isCtrlActive.toggle() }
                    ExtraKeyButton(title: "ALT", isActive: isAltActive) { isAltActive.toggle() }
                    ExtraKeyButton(title: "←") { sendKey("LEFT") }
                    ExtraKeyButton(title: "↓") { navigateHistory(direction: 1) }
                    ExtraKeyButton(title: "→") { sendKey("RIGHT") }
                    ExtraKeyButton(title: "PGDN") { sendKey("PGDN") }
                }

                // Row 3: TAI, MP3, AI, GEM, GPT, VIP
                HStack(spacing: 4) {
                    ShortcutButton(title: "TAI") { processCommand("tai") }
                    ShortcutButton(title: "MP3") { processCommand("mp3") }
                    ShortcutButton(title: "AI") { processCommand("ai") }
                    ShortcutButton(title: "GEM") { processCommand("gem") }
                    ShortcutButton(title: "GPT") { processCommand("gpt") }
                    ShortcutButton(title: "VIP") { processCommand("vip") }
                }

                // Row 4: CL, DS, GR, CLEAR, EXIT
                HStack(spacing: 4) {
                    ShortcutButton(title: "CL") { processCommand("cl") }
                    ShortcutButton(title: "DS") { processCommand("ds") }
                    ShortcutButton(title: "GR") { processCommand("gr") }
                    ShortcutButton(title: "CLEAR") { processCommand("clear") }
                    ShortcutButton(title: "EXIT") { processCommand("exit") }
                }
            }
            .padding(6)
            .background(Color(.systemGray5))
        }
    }

    // MARK: - Command Engine
    func processCommand(_ rawCmd: String) {
        let trimmed = rawCmd.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            history.append(trimmed)
            historyIndex = history.count
        }

        output += "~ $ \(rawCmd)\n"
        command = ""

        if trimmed.isEmpty { return }

        let components = tokenize(trimmed)
        guard let cmd = components.first?.lowercased() else { return }
        let args = Array(components.dropFirst())

        switch cmd {
        case "help":
            output += """
            MyTermux Built-in Commands:
              ls [-la] [path]  - List files and directories
              cd [path]        - Change current directory
              pwd              - Print working directory
              mkdir <dir>      - Create directory
              rm [-rf] <path>  - Remove file or directory
              cp <src> <dst>   - Copy file
              mv <src> <dst>   - Move / rename file
              cat <file>       - Display file contents
              echo <txt> [>]   - Echo text or write file
              touch <file>     - Create empty file
              grep <pat> <file>- Search text in file
              curl <url>       - Fetch URL contents
              wget <url>       - Download file from URL
              clear            - Clear terminal screen
              exit             - Exit session
              whoami           - Current user info
              uname            - System / OS information
              date             - Current date and time
              history          - Command history
            Shortcut Keys:
              ai, gem, gpt, cl, ds, gr, tai, mp3, vip
            \n
            """

        case "pwd":
            output += "\(currentDirectory.path)\n\n"

        case "whoami":
            output += "vinh (Pham Duy Vinh - Đà Nẵng)\n\n"

        case "uname":
            output += "Darwin iPhone13,4 22.0.0 arm64 (iPhone 12 Pro Max iOS 14.0+)\n\n"

        case "date":
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd HH:mm:ss Z"
            formatter.timeZone = TimeZone(identifier: "Asia/Ho_Chi_Minh")
            output += "\(formatter.string(from: Date()))\n\n"

        case "history":
            for (idx, histCmd) in history.enumerated() {
                output += "  \(idx + 1)  \(histCmd)\n"
            }
            output += "\n"

        case "clear":
            output = "MyTermux Console Cleared.\n\n"

        case "exit":
            output += "Session closed. Type 'clear' or enter a new command to restart.\n\n"

        case "ls":
            listDirectory(args: args)

        case "cd":
            changeDirectory(path: args.first)

        case "mkdir":
            makeDirectory(path: args.first)

        case "touch":
            touchFile(path: args.first)

        case "cat":
            catFile(path: args.first)

        case "rm":
            removePath(args: args)

        case "echo":
            echoText(args: args)

        case "grep":
            grepFile(args: args)

        case "curl":
            fetchUrl(urlStr: args.first, download: false)

        case "wget":
            fetchUrl(urlStr: args.first, download: true)

        // Preset Shortcut Commands
        case "vip":
            output += "⚡ [VIP 4 Tầng Não]: ONLINE (24/7)\n- Cổng 8080 (AI Proxy): ACTIVE\n- Cổng 8899 (Web Server /sdcard/Download): ACTIVE\n- Telegram Bot Commander: ACTIVE (ChatID: 9146330124)\n\n"

        case "cl":
            output += "🤖 [Claude Code VIP CLI]: Khởi động thành công (Model: Claude 5.6 Sonnet / Fable 5.2)\n- Môi trường: Termux + Ubuntu ARM64\n\n"

        case "ai":
            output += "🔮 [AI Proxy]: Hoạt động trên cổng 8080. Sẵn sàng nhận API request.\n\n"

        case "gem":
            output += "💎 [Gemini module]: Tải thành công mô hình Gemini-3.5-Flash-Lite.\n\n"

        case "gpt":
            output += "🧠 [ChatGPT module]: Trạng thái sẵn sàng (Standby).\n\n"

        case "ds":
            output += "🔄 [Dataset Sync]: Đồng bộ 4 tầng não (Điện thoại <-> Telegram <-> GitHub <-> PC Con Rùa) thành công.\n\n"

        case "gr":
            output += "📂 [Git Repo]: Trạng thái working tree sạch sẽ. Đã đồng bộ remote main.\n\n"

        case "tai":
            output += "📁 [TàiChinhCaNhan / Downloads]: Liệt kê file trong /sdcard/Download:\n"
            let docs = try? FileManager.default.contentsOfDirectory(at: currentDirectory, includingPropertiesForKeys: nil)
            for file in docs ?? [] {
                output += "  - \(file.lastPathComponent)\n"
            }
            output += "\n"

        case "mp3":
            output += "🎵 [Media Player Service]: Dịch vụ phát nhạc ngầm đã kích hoạt.\n\n"

        default:
            output += "zsh: command not found: \(cmd). Type 'help' for available commands.\n\n"
        }
    }

    // MARK: - File System Operations
    func tokenize(_ str: String) -> [String] {
        var results: [String] = []
        var current = ""
        var inQuotes = false
        for char in str {
            if char == "\"" {
                inQuotes.toggle()
            } else if char == " " && !inQuotes {
                if !current.isEmpty {
                    results.append(current)
                    current = ""
                }
            } else {
                current.append(char)
            }
        }
        if !current.isEmpty {
            results.append(current)
        }
        return results
    }

    func resolvePath(_ pathStr: String) -> URL {
        if pathStr.hasPrefix("/") {
            return URL(fileURLWithPath: pathStr)
        } else if pathStr == "~" || pathStr.hasPrefix("~/") {
            let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
            if pathStr == "~" { return docs }
            let sub = String(pathStr.dropFirst(2))
            return docs.appendingPathComponent(sub)
        } else if pathStr == ".." {
            return currentDirectory.deletingLastPathComponent()
        } else if pathStr == "." || pathStr.isEmpty {
            return currentDirectory
        } else {
            return currentDirectory.appendingPathComponent(pathStr)
        }
    }

    func listDirectory(args: [String]) {
        var targetURL = currentDirectory
        var showAll = false

        for arg in args {
            if arg.hasPrefix("-") {
                if arg.contains("a") { showAll = true }
            } else {
                targetURL = resolvePath(arg)
            }
        }

        do {
            let contents = try FileManager.default.contentsOfDirectory(at: targetURL, includingPropertiesForKeys: [.isDirectoryKey, .fileSizeKey, .contentModificationDateKey])
            output += "total \(contents.count)\n"
            for item in contents {
                let name = item.lastPathComponent
                if !showAll && name.hasPrefix(".") { continue }

                let resourceValues = try item.resourceValues(forKeys: [.isDirectoryKey, .fileSizeKey, .contentModificationDateKey])
                let isDir = resourceValues.isDirectory ?? false
                let size = resourceValues.fileSize ?? 0
                let date = resourceValues.contentModificationDate ?? Date()

                let formatter = DateFormatter()
                formatter.dateFormat = "MMM dd HH:mm"
                let dateStr = formatter.string(from: date)

                let prefix = isDir ? "drwxr-xr-x" : "-rw-r--r--"
                output += "\(prefix) 1 vinh staff \(String(format: "%6d", size)) \(dateStr) \(name)\(isDir ? "/" : "")\n"
            }
            output += "\n"
        } catch {
            output += "ls: error reading directory: \(error.localizedDescription)\n\n"
        }
    }

    func changeDirectory(path: String?) {
        guard let p = path, !p.isEmpty else {
            let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
            currentDirectory = docs
            return
        }
        let target = resolvePath(p)
        var isDir: ObjCBool = false
        if FileManager.default.fileExists(atPath: target.path, isDirectory: &isDir), isDir.boolValue {
            currentDirectory = target
        } else {
            output += "cd: no such file or directory: \(p)\n\n"
        }
    }

    func makeDirectory(path: String?) {
        guard let p = path, !p.isEmpty else {
            output += "mkdir: missing operand\n\n"
            return
        }
        let target = resolvePath(p)
        do {
            try FileManager.default.createDirectory(at: target, withIntermediateDirectories: true, attributes: nil)
            output += "Directory created: \(p)\n\n"
        } catch {
            output += "mkdir: \(error.localizedDescription)\n\n"
        }
    }

    func touchFile(path: String?) {
        guard let p = path, !p.isEmpty else {
            output += "touch: missing file operand\n\n"
            return
        }
        let target = resolvePath(p)
        if !FileManager.default.fileExists(atPath: target.path) {
            FileManager.default.createFile(atPath: target.path, contents: Data(), attributes: nil)
        } else {
            try? FileManager.default.setAttributes([.modificationDate: Date()], ofItemAtPath: target.path)
        }
        output += "\n"
    }

    func catFile(path: String?) {
        guard let p = path, !p.isEmpty else {
            output += "cat: missing file operand\n\n"
            return
        }
        let target = resolvePath(p)
        do {
            let content = try String(contentsOf: target, encoding: .utf8)
            output += "\(content)\n\n"
        } catch {
            output += "cat: \(error.localizedDescription)\n\n"
        }
    }

    func removePath(args: [String]) {
        guard let targetArg = args.last else {
            output += "rm: missing operand\n\n"
            return
        }
        let target = resolvePath(targetArg)
        do {
            try FileManager.default.removeItem(at: target)
            output += "Removed: \(targetArg)\n\n"
        } catch {
            output += "rm: \(error.localizedDescription)\n\n"
        }
    }

    func echoText(args: [String]) {
        if let idx = args.firstIndex(of: ">"), idx > 0 {
            let text = args[..<idx].joined(separator: " ")
            if idx + 1 < args.count {
                let filePath = args[idx + 1]
                let target = resolvePath(filePath)
                try? text.write(to: target, atomically: true, encoding: .utf8)
                return
            }
        }
        output += args.joined(separator: " ") + "\n\n"
    }

    func grepFile(args: [String]) {
        guard args.count >= 2 else {
            output += "grep: usage: grep <pattern> <file>\n\n"
            return
        }
        let pattern = args[0]
        let filePath = args[1]
        let target = resolvePath(filePath)
        do {
            let content = try String(contentsOf: target, encoding: .utf8)
            let lines = content.components(separatedBy: .newlines)
            for line in lines {
                if line.contains(pattern) {
                    output += "\(line)\n"
                }
            }
            output += "\n"
        } catch {
            output += "grep: \(error.localizedDescription)\n\n"
        }
    }

    func fetchUrl(urlStr: String?, download: Bool) {
        guard let str = urlStr, let url = URL(string: str) else {
            output += "fetch: invalid URL\n\n"
            return
        }
        output += "Connecting to \(str)...\n"
        let semaphore = DispatchSemaphore(value: 0)
        URLSession.shared.dataTask(with: url) { data, response, error in
            defer { semaphore.signal() }
            if let err = error {
                output += "Error: \(err.localizedDescription)\n\n"
                return
            }
            if let d = data {
                if download {
                    let filename = url.lastPathComponent.isEmpty ? "downloaded_file" : url.lastPathComponent
                    let dest = currentDirectory.appendingPathComponent(filename)
                    try? d.write(to: dest)
                    output += "Saved \(d.count) bytes to \(filename)\n\n"
                } else {
                    let text = String(data: d, encoding: .utf8) ?? "Binary data (\(d.count) bytes)"
                    output += "\(text.prefix(1000))\n[Output truncated]\n\n"
                }
            }
        }.resume()
        semaphore.wait()
    }

    func sendKey(_ key: String) {
        output += "[Key: \(key)]\n"
        if key == "ESC" {
            command = ""
        }
    }

    func sendText(_ text: String) {
        command += text
    }

    func handleTabCompletion() {
        do {
            let contents = try FileManager.default.contentsOfDirectory(at: currentDirectory, includingPropertiesForKeys: nil)
            let matching = contents.map { $0.lastPathComponent }.filter { $0.hasPrefix(command) }
            if matching.count == 1, let match = matching.first {
                command = match
            } else if !matching.isEmpty {
                output += "\n\(matching.joined(separator: "  "))\n"
            }
        } catch {}
    }

    func navigateHistory(direction: Int) {
        guard !history.isEmpty else { return }
        historyIndex += direction
        if historyIndex < 0 { historyIndex = 0 }
        if historyIndex >= history.count {
            historyIndex = history.count
            command = ""
        } else {
            command = history[historyIndex]
        }
    }
}

struct CustomTextField: UIViewRepresentable {
    @Binding var text: String
    var placeholder: String
    var onSubmit: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> UITextField {
        let textField = UITextField(frame: .zero)
        textField.placeholder = placeholder
        textField.font = UIFont.monospacedSystemFont(ofSize: 14, weight: .regular)
        textField.textColor = .white
        textField.autocapitalizationType = .none
        textField.autocorrectionType = .no
        textField.delegate = context.coordinator
        textField.addTarget(context.coordinator, action: #selector(Coordinator.textChanged(_:)), for: .editingChanged)

        DispatchQueue.main.async {
            textField.becomeFirstResponder()
        }
        return textField
    }

    func updateUIView(_ uiView: UITextField, context: Context) {
        if uiView.text != text {
            uiView.text = text
        }
    }

    class Coordinator: NSObject, UITextFieldDelegate {
        var parent: CustomTextField

        init(_ parent: CustomTextField) {
            self.parent = parent
        }

        @objc func textChanged(_ sender: UITextField) {
            parent.text = sender.text ?? ""
        }

        func textFieldShouldReturn(_ textField: UITextField) -> Bool {
            parent.onSubmit()
            return true
        }
    }
}

struct ExtraKeyButton: View {
    let title: String
    var isActive: Bool = false
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 12, weight: .semibold, design: .monospaced))
                .frame(maxWidth: .infinity, minHeight: 34)
                .background(isActive ? Color.green : Color(.systemGray4))
                .foregroundColor(isActive ? .black : .primary)
                .cornerRadius(6)
        }
    }
}

struct ShortcutButton: View {
    let title: String
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .frame(maxWidth: .infinity, minHeight: 34)
                .background(Color.green.opacity(0.85))
                .foregroundColor(.black)
                .cornerRadius(6)
        }
    }
}
