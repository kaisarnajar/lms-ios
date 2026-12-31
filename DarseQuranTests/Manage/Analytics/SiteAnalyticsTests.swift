import XCTest
@testable import DarseQuran

@MainActor
final class SiteAnalyticsTests: XCTestCase {
    private var server: StubServer!
    private let failUser = Locked(false)

    private nonisolated static let report = #"""
    {"success":true,"configured":true,"range":28,"ranges":[7,28,90],"report":{
    "summary":{"activeUsers":1234567,"sessions":10,"pageViews":20,"newUsers":3},
    "pages":[{"path":"/courses","views":9,"users":4}],
    "visitors":[{"key":"u1","userId":"u1","name":"Amina","email":"amina@example.test","sessions":2,"pageViews":5},
    {"key":"u2","userId":"u2","name":null,"email":null,"sessions":1,"pageViews":1},
    {"key":"(not set)","userId":null,"name":null,"email":null,"sessions":7,"pageViews":14}],
    "audience":[{"country":"India","device":"mobile","sessions":8}]},"visitorPages":PAGES}
    """#

    override func setUp() async throws {
        server = StubServer()
        let failUser = self.failUser
        server.handler = { request in
            let user = URLComponents(url: request.url, resolvingAgainstBaseURL: false)?.queryItems?.first { $0.name == "user" }?.value
            if user != nil, failUser.get { return .json(#"{"error":"Could not load the reports."}"#, status: 502) }
            return .json(Self.report.replacingOccurrences(of: "PAGES", with: user == nil ? "null" : #"[{"path":"/faq","views":3}]"#))
        }
    }

    override func tearDown() async throws { CurrentEnvironment.testBaseUrl = nil; server = nil }

    private func queries() -> [[String: String]] {
        server.requests.map { request in
            let items = URLComponents(url: request.url, resolvingAgainstBaseURL: false)?.queryItems ?? []
            return Dictionary(items.map { ($0.name, $0.value ?? "") }) { $1 }
        }
    }

    private func loadedModel() async -> SiteAnalyticsModel {
        let model = SiteAnalyticsModel(app: testContainer(server))
        await waitUntil { model.report.value != nil }
        return model
    }

    func testTheReportLoadsForTwentyEightDays() async {
        let model = await loadedModel()
        XCTAssertEqual([["range": "28"]], queries())
        XCTAssertEqual([7, 28, 90], model.ranges)
        XCTAssertEqual(["Amina", "Account no longer exists", "Guest (not signed in)"], model.report.value?.report?.visitors.map(\.displayName))
        XCTAssertEqual("12,34,567", formatCount(model.report.value?.report?.summary.activeUsers ?? 0))
    }

    func testAVisitorsPagesOpenKeepTheRangeAndClear() async {
        let model = await loadedModel()
        model.openVisitor(model.report.value!.report!.visitors[0])
        await waitUntil { model.visitorPages.value == [VisitorPage(path: "/faq", views: 3)] }
        model.selectRange(7)
        await waitUntil { model.report.value != nil }
        XCTAssertEqual(["range": "7", "user": "u1"], queries().last)
        model.clearVisitor()
        XCTAssertNil(model.visitor)
    }

    func testTheReportStaysWhenAVisitorsPagesFail() async {
        let model = await loadedModel()
        failUser.set(true)
        model.openVisitor(model.report.value!.report!.visitors[0])
        await waitUntil { model.visitorPages == .failed("Could not load the reports.") }
        XCTAssertNotNil(model.report.value?.report)
    }

    func testNotConnectedHasNoReport() throws {
        let json = #"{"success":true,"range":28,"ranges":[7,28,90],"configured":false,"report":null,"visitorPages":null}"#
        let r = try JSONDecoder().decode(AnalyticsResponse.self, from: Data(json.utf8))
        XCTAssertFalse(r.configured)
        XCTAssertNil(r.report)
    }

    func testAServerErrorIsShownAsItsMessage() async {
        server.handler = { _ in .json(#"{"error":"Could not load the Google Analytics reports. Please try again later."}"#, status: 502) }
        let model = SiteAnalyticsModel(app: testContainer(server))
        await waitUntil { !model.report.isLoading }
        XCTAssertEqual(.failed("Could not load the Google Analytics reports. Please try again later."), model.report)
    }
}
