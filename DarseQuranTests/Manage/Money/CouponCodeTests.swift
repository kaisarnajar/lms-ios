import XCTest
@testable import DarseQuran

/// Ported from Android's CouponCodeTest.
final class CouponCodeTests: XCTestCase {
    func testASuggestedCodeKeepsItsPrefixAndAvoidsLookAlikeCharacters() {
        for _ in 0..<200 {
            let code = suggestCouponCode(prefix: "SPC-")
            XCTAssertEqual(10, code.count)
            XCTAssertTrue(code.hasPrefix("SPC-") && code.dropFirst(4).allSatisfy(couponCodeAlphabet.contains))
        }
        XCTAssertFalse("01IO".contains(where: couponCodeAlphabet.contains))
    }

    func testBothFeesSaysASecondCodeIsMade() {
        XCTAssertTrue(specialCouponCovers("BOTH").contains("-C"))
        XCTAssertEqual("Covers one course-fee payment.", specialCouponCovers("COURSE"))
        XCTAssertEqual("Covers the enrollment fee.", specialCouponCovers("ENROLLMENT"))
    }

    @MainActor
    func testTheFormNeedsACourseAStudentAndAFairDiscountThenPostsThem() async {
        let server = StubServer()
        defer { CurrentEnvironment.testBaseUrl = nil }
        let model = SpecialCouponModel(app: testContainer(server))
        model.courseId = "c1"
        model.percentage = "50"
        XCTAssertFalse(model.complete, "no student yet")
        model.studentFilter = "studentId=s1"
        XCTAssertTrue(model.complete)
        model.percentage = "101"
        XCTAssertFalse(model.complete)
        model.percentage = "50"
        model.code = String(repeating: "A", count: 31)
        XCTAssertFalse(model.complete, "the second code needs room for -C")
        model.applyTo = "COURSE"
        XCTAssertTrue(model.complete)

        var created = false
        model.create { created = true }
        await waitUntil { created }
        let post = server.requests.first { $0.method == "POST" }
        XCTAssertEqual("/api/v1/admin/coupons/special", post?.path)
        let body = post.map { String(decoding: $0.body, as: UTF8.self) } ?? ""
        for part in ["name=\"courseId\"", "name=\"userId\"", "name=\"applyTo\"", "name=\"validUntil\""] { XCTAssertTrue(body.contains(part), part) }
    }
}
