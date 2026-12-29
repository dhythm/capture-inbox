import Foundation

struct MarkdownWriter {
    let folder: URL
    let date: Date

    private func formatted(_ format: String) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = format
        return formatter.string(from: date)
    }

    func saveImage(pngData: Data) -> String? {
        let directory = folder.appendingPathComponent("attachments", isDirectory: true)
        let base = formatted("yyyy-MM-dd-HHmmss")
        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            var index = 0
            while true {
                let name = index == 0 ? "\(base).png" : "\(base)-\(index).png"
                do {
                    try pngData.write(to: directory.appendingPathComponent(name), options: .withoutOverwriting)
                    return name
                } catch CocoaError.fileWriteFileExists {
                    index += 1
                }
            }
        } catch {
            return nil
        }
    }

    func formattedEntry(category: CaptureCategory?, tags: [String], summary: String?,
                        body: String?, imageName: String?) -> String {
        var entry = "\n## \(formatted("HH:mm:ss"))\n\n- 分類: \(category?.rawValue ?? "未分類")\n"
        if category != nil {
            let labels = tags.joined(separator: " ")
                .split(whereSeparator: { $0.isWhitespace })
                .map { $0.drop(while: { $0 == "#" }) }.filter { !$0.isEmpty }
            if !labels.isEmpty {
                entry += "- タグ: " + labels.prefix(3).map { "#\($0)" }.joined(separator: " ") + "\n"
            }
            if let summary {
                let line = summary.trimmingCharacters(in: .whitespacesAndNewlines)
                if !line.isEmpty { entry += "- 要約: \(line)\n" }
            }
        }
        if let imageName { entry += "\n![capture](attachments/\(imageName))\n" }
        if let body, !body.isEmpty {
            entry += "\n" + body
            if !body.hasSuffix("\n") { entry += "\n" }
        }
        return entry
    }

    var dailyFile: (day: String, name: String) {
        let day = formatted("yyyy-MM-dd")
        return (day, day + ".md")
    }

    func writeEntry(category: CaptureCategory?, tags: [String], summary: String?,
                    body: String?, imageName: String?) throws {
        let (day, name) = dailyFile
        let entry = formattedEntry(category: category, tags: tags, summary: summary,
                                   body: body, imageName: imageName)

        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let file = folder.appendingPathComponent(name)
        if !FileManager.default.fileExists(atPath: file.path) {
            try Data("# \(day)\n".utf8).write(to: file, options: .withoutOverwriting)
        }
        let handle = try FileHandle(forWritingTo: file)
        defer { try? handle.close() }
        try handle.seekToEnd()
        try handle.write(contentsOf: Data(entry.utf8))
    }
}
