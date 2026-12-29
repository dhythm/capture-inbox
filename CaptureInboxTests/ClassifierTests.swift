import XCTest
@testable import CaptureInbox

final class ClassifierTests: XCTestCase {
    func testModelLabels() {
        XCTAssertEqual(CaptureCategory.allCases.count, 5)
        XCTAssertEqual(CaptureCategory(modelLabel: "予定"), .schedule)
        XCTAssertEqual(CaptureCategory(modelLabel: "お金"), .money)
        XCTAssertEqual(CaptureCategory(modelLabel: "メモ"), .memo)
        XCTAssertEqual(CaptureCategory(modelLabel: "連絡"), .contact)
        XCTAssertEqual(CaptureCategory(modelLabel: "その他"), .other)
        XCTAssertEqual(CaptureCategory(modelLabel: "不明"), .other)
        XCTAssertEqual(CaptureCategory(modelLabel: ""), .other)
    }

    func testPromptKeepsFirst800Characters() {
        let limit = String(repeating: "あ", count: 799) + "👩‍💻"
        XCTAssertEqual(Classifier.promptText(""), "")
        XCTAssertEqual(Classifier.promptText(limit), limit)
        XCTAssertEqual(Classifier.promptText(limit + "余分"), limit)
    }
}
