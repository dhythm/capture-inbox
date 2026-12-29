import Foundation
import XCTest
@testable import CaptureInbox

final class MarkdownWriterTests: XCTestCase {
    private var writer: MarkdownWriter {
        let components = DateComponents(year: 2026, month: 2, day: 3, hour: 14, minute: 5, second: 6)
        let date = Calendar(identifier: .gregorian).date(from: components)!
        return MarkdownWriter(folder: URL(fileURLWithPath: "/"), date: date)
    }

    func testDailyFile() {
        XCTAssertEqual(writer.dailyFile.day, "2026-02-03")
        XCTAssertEqual(writer.dailyFile.name, "2026-02-03.md")
    }

    func testCompleteEntryNormalizesAndLimitsTags() {
        let entry = writer.formattedEntry(category: .schedule, tags: ["##会議 #", "仕事\t東京", "除外"],
                                          summary: "  定例会議\n", body: "本文\n次の行", imageName: "shot.png")
        XCTAssertEqual(entry, """

        ## 14:05:06

        - 分類: 予定
        - タグ: #会議 #仕事 #東京
        - 要約: 定例会議

        ![capture](attachments/shot.png)

        本文
        次の行

        """)
    }

    func testUnclassifiedEntryPreservesLongBodyAndFinalNewline() {
        let body = String(repeating: "文", count: 1200) + "\n"
        let entry = writer.formattedEntry(category: nil, tags: ["無視"], summary: "無視",
                                          body: body, imageName: nil)
        XCTAssertEqual(entry, "\n## 14:05:06\n\n- 分類: 未分類\n\n" + body)
    }

    func testEmptyFieldsAreOmitted() {
        let entry = writer.formattedEntry(category: .memo, tags: ["###", " "], summary: " \n",
                                          body: "", imageName: nil)
        XCTAssertEqual(entry, "\n## 14:05:06\n\n- 分類: メモ\n")
    }
}
