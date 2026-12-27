import AppKit

enum ClipboardReader {
    enum Content {
        case image(NSImage)
        case text(String)
        case empty
    }

    static func read() -> Content {
        let board = NSPasteboard.general
        if board.canReadObject(forClasses: [NSImage.self], options: nil),
           let image = NSImage(pasteboard: board) {
            return .image(image)
        }
        if let text = board.string(forType: .string),
           !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return .text(text)
        }
        return .empty
    }

    static func pngData(from image: CGImage) -> Data? {
        NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])
    }
}
