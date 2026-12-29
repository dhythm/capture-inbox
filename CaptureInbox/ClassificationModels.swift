import FoundationModels

enum CaptureCategory: String, CaseIterable {
    case schedule = "予定"
    case money = "お金"
    case memo = "メモ"
    case contact = "連絡"
    case other = "その他"

    init(modelLabel: String) {
        self = CaptureCategory(rawValue: modelLabel) ?? .other
    }
}

@Generable(description: "クリップボードから取り込んだテキストの分類結果")
struct CaptureClassification {
    @Guide(description: "分類。次の5つのうち必ず1つだけ: 予定 / お金 / メモ / 連絡 / その他")
    var category: String
    @Guide(description: "内容を表すタグ。日本語の短い単語を最大3つ。なければ空にする", .maximumCount(3))
    var tags: [String]
    @Guide(description: "内容の一言要約。40字以内の日本語1文")
    var summary: String
}
