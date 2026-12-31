import XCTest
@testable import DarseQuran

final class AboutTests: XCTestCase {
    func testTheLeadersCarryTheWebsitesRoles() {
        XCTAssertEqual(["Founder & Executive Director", "Chief Technology Officer"], aboutLeaders.map(\.badge))
        XCTAssertEqual("Pursuing B.Sc. (Hons.) Geology at Cluster University Srinagar", aboutLeaders[0].line)
        XCTAssertNil(aboutLeaders[0].linkedIn)
    }

    func testCommitteeMembersHaveAPictureOrTheirInitials() {
        XCTAssertEqual(["/team/rayees-ah-magray.jpg", "/team/mufti-shakeel-ah-qasmi.jpg"], aboutCommittee.compactMap(\.image))
        XCTAssertEqual(["RM", "HR", "MR", "AB", "SQ", "AJ", "AQ"], aboutCommittee.map(\.initials))
    }

    func testEveryQuestionHasOneAnswer() {
        let questions = faqGroups.flatMap(\.items).map(\.question)
        XCTAssertEqual(["About the academy", "Classes", "Courses", "Fees and enrollment"], faqGroups.map(\.heading))
        XCTAssertEqual(20, questions.count)
        XCTAssertEqual(questions.count, Set(questions).count)
    }

    func testTheWebsitesOwnPagesOpenInTheApp() {
        XCTAssertEqual(.route(.about), routeForHref("/about#contact", shell: .student))
        XCTAssertEqual(.route(.faq), routeForHref("/faq", shell: .student))
        XCTAssertEqual(.route(.contact), routeForHref("/contact/", shell: .student))
        XCTAssertEqual(.route(.bookstore), routeForHref("/bookstore", shell: .student))
    }

    func testPagesTheAppDoesNotHaveStayOnTheWebsite() {
        XCTAssertNil(routeForHref("/learn", shell: .student))
        XCTAssertNil(routeForHref("/", shell: .student))
    }
}
