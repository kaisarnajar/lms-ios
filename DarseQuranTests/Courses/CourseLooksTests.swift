import XCTest
@testable import DarseQuran

/// Ported from Android's CourseLooksTest.
final class CourseLooksTests: XCTestCase {
    func testTheFirstWordTheWebsiteLooksForDecidesACoursesPicture() {
        XCTAssertEqual(.tajweed, CourseKind.of("Quran & Tajweed"))
        XCTAssertEqual(.hifz, CourseKind.of("Hifz ul Quran"))
        XCTAssertEqual(.duas, CourseKind.of("Daily Adhkar"))
        XCTAssertEqual(.islamic, CourseKind.of("ISLAMIC STUDIES"))
        XCTAssertEqual(.other, CourseKind.of(""))
    }

    @MainActor
    func testEveryKindHasItsPicture() {
        for kind in CourseKind.allCases { XCTAssertNotNil(UIImage(named: kind.icon), kind.icon) }
    }

    func testKeyFactsSayWhatIsMissingInsteadOfLeavingAGap() {
        let facts = Dictionary(uniqueKeysWithValues: courseKeyFacts(Course(id: "c", title: "Nazira")).map { ($0.label, $0.value) })
        XCTAssertEqual("To be announced", facts["Starts"])
        XCTAssertEqual("To be announced", facts["Teacher"])
        XCTAssertEqual("All levels", facts["Level"])
        XCTAssertEqual("Free", facts["Enrollment fee"])
        XCTAssertEqual("Yes, on completion", facts["Certificate"])
    }
}
