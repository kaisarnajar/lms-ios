import SwiftUI
import XCTest
@testable import DarseQuran

/// The website's blog-indo-pak-arabic.test.tsx, plus headings, lists and Urdu.
@MainActor
final class IndoPakArabicTests: XCTestCase {
    private func blocks(_ html: String) throws -> [HtmlBlock] {
        try XCTUnwrap(renderHtmlBlocks(html, serif: true, indoPakArabic: true))
    }

    private func indoPak(_ blocks: [HtmlBlock]) -> [String] {
        blocks.flatMap { block in
            block.text.runs.filter { $0.uiKit.font?.fontName == FontName.indoPak }.map { String(block.text[$0.range].characters) }
        }
    }

    func testAWholeArabicParagraphStandsAlone() throws {
        let arabic = "إِنَّ لِرَبِّكَ عَلَيْكَ حَقًّا، وَلِنَفْسِكَ"
        let blocks = try blocks("<p>Before</p><blockquote><p>\(arabic)</p></blockquote><p>After</p>")
        XCTAssertEqual([false, true, false], blocks.map(\.arabic))
        XCTAssertEqual([arabic], indoPak(blocks))
    }

    func testOnlyTheArabicInsideAnEnglishSentenceIsMarked() throws {
        let blocks = try blocks("<p>Umar <em>رضي الله عنه</em> said</p>")
        XCTAssertEqual([false], blocks.map(\.arabic))
        XCTAssertEqual(["رضي الله عنه"], indoPak(blocks))
    }

    func testUrduParagraphsAndEnglishTextAreLeftAlone() throws {
        XCTAssertEqual([], indoPak(try blocks("<p>ماہنامہ دارالعلوم</p>")))
        XCTAssertEqual([], indoPak(try blocks("<p>The Prophet ﷺ said</p>")))
    }

    func testHeadingsAndListItemsKeepTheirPlace() throws {
        let blocks = try blocks("<h2>القرآن</h2><ul><li>الحمد لله</li></ul><p>Text</p>")
        XCTAssertEqual([false], blocks.map(\.arabic))
        XCTAssertEqual(["القرآن", "الحمد لله"], indoPak(blocks))
    }
}
