import XCTest
@testable import DarseQuran

final class BundledFontsTests: XCTestCase {
    @MainActor
    func testEveryBundledFaceLoadsByName() {
        let names = [
            FontName.serifSemiBold, FontName.serifRegular, FontName.serifItalic, FontName.sansRegular, FontName.sansMedium,
            FontName.sansSemiBold, FontName.arabicRegular, FontName.arabicBold, FontName.indoPak,
        ]
        for name in names { XCTAssertNotNil(UIFont(name: name, size: 16), name) }
    }

    @MainActor
    func testVersesAreSetInIndoPakNastaleeq() {
        XCTAssertEqual(FontName.indoPak, Typo.arabic.fontName)
        XCTAssertEqual(52, Typo.arabic.lineHeight)
    }
}
