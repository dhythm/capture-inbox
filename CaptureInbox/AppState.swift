import SwiftUI
import AppKit

@MainActor
final class AppState: ObservableObject {
    static let shared = AppState()

    @Published var outputFolderPath: String {
        didSet { UserDefaults.standard.set(outputFolderPath, forKey: "outputFolderPath") }
    }
    @Published private(set) var lastStatus = "取り込み待ちです"
    @Published private(set) var isProcessing = false
    @Published private(set) var modelAvailabilityMessage: String?
    @Published private(set) var hotKeyRegistered = false

    private let hotKey = HotKeyManager()
    private var pending: Task<Void, Never>?
    private var count = 0

    private init() {
        outputFolderPath = UserDefaults.standard.string(forKey: "outputFolderPath")
            ?? NSHomeDirectory() + "/Documents/CaptureInbox"
    }

    func start() {
        refreshAvailability()
        hotKeyRegistered = hotKey.register { [weak self] in
            self?.captureFromClipboard()
        }
    }

    func refreshAvailability() {
        modelAvailabilityMessage = ModelAvailability.check().message
    }

    private var folder: URL {
        URL(fileURLWithPath: (outputFolderPath as NSString).expandingTildeInPath, isDirectory: true)
    }

    func openFolder() {
        let url = folder
        Task {
            do {
                try await Task.detached {
                    try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
                }.value
                if !NSWorkspace.shared.open(url) { lastStatus = "フォルダを開けませんでした" }
            } catch {
                lastStatus = error.localizedDescription
            }
        }
    }

    func captureFromClipboard() {
        // 処理待ちの間にクリップボードや保存先が変わっても、押した時点の内容を使う。
        let writer = MarkdownWriter(folder: folder, date: Date())
        let content: Snapshot
        switch ClipboardReader.read() {
        case .empty:
            lastStatus = "クリップボードが空でした"
            return
        case .text(let text):
            content = .text(text)
        case .image(let image):
            guard let cg = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
                lastStatus = "画像を読み込めませんでした"
                return
            }
            content = .image(cg)
        }

        let previous = pending
        count += 1
        isProcessing = true
        pending = Task {
            await previous?.value
            lastStatus = await Task.detached(priority: .userInitiated) {
                await Self.save(content, with: writer)
            }.value
            refreshAvailability()
            count -= 1
            if count == 0 {
                pending = nil
                isProcessing = false
            }
        }
    }

    private enum Snapshot {
        case text(String)
        case image(CGImage)
    }

    private nonisolated static func save(_ content: Snapshot,
                                         with writer: MarkdownWriter) async -> String {
        var imageName: String?
        let body: String?
        switch content {
        case .text(let text):
            body = text
        case .image(let cg):
            guard let data = ClipboardReader.pngData(from: cg),
                  let name = writer.saveImage(pngData: data) else {
                return "画像を保存できませんでした。出力先を確認してください"
            }
            imageName = name
            let text = OCRService.recognizeText(in: cg)
            body = text.isEmpty ? nil : text
        }

        var result: CaptureClassification?
        if let body { result = await Classifier.classify(text: body) }
        let category = result.map { CaptureCategory(rawValue: $0.category) ?? .other }
        do {
            try writer.writeEntry(category: category, tags: result?.tags ?? [],
                                  summary: result?.summary, body: body, imageName: imageName)
            let time = writer.date.formatted(date: .omitted, time: .shortened)
            return "\(time) に取り込みました（分類: \(category?.rawValue ?? "未分類")）"
        } catch {
            let saved = imageName.map { "（画像は attachments/\($0) に保存済み）" } ?? ""
            return "Markdown の追記に失敗しました\(saved) \(error.localizedDescription)"
        }
    }
}
