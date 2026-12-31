import Foundation

struct AnalyticsSummary: Model {
    @Default<Zero> var activeUsers: Int = 0
    @Default<Zero> var sessions: Int = 0
    @Default<Zero> var pageViews: Int = 0
    @Default<Zero> var newUsers: Int = 0
}

struct AnalyticsPage: Model {
    var path: String
    @Default<Zero> var views: Int = 0
    @Default<Zero> var users: Int = 0
}

struct AnalyticsVisitor: Model, Identifiable {
    var key: String
    var userId: String? = nil
    var name: String? = nil
    var email: String? = nil
    @Default<Zero> var sessions: Int = 0
    @Default<Zero> var pageViews: Int = 0

    var id: String { key }
    var signedIn: Bool { userId != nil }
    var displayName: String { signedIn ? name ?? email ?? "Account no longer exists" : "Guest (not signed in)" }
}

struct AnalyticsAudience: Model {
    var country: String
    var device: String
    @Default<Zero> var sessions: Int = 0
}

struct AnalyticsReport: Model {
    var summary: AnalyticsSummary
    @Default<Empty.List<AnalyticsPage>> var pages: [AnalyticsPage] = []
    @Default<Empty.List<AnalyticsVisitor>> var visitors: [AnalyticsVisitor] = []
    @Default<Empty.List<AnalyticsAudience>> var audience: [AnalyticsAudience] = []
}

struct VisitorPage: Model {
    var path: String
    @Default<Zero> var views: Int = 0
}

struct AnalyticsResponse: Model {
    @Default<False> var configured: Bool = false
    @Default<Empty.List<Int>> var ranges: [Int] = []
    var report: AnalyticsReport? = nil
    var visitorPages: [VisitorPage]? = nil
}

struct AnalyticsAPI: StaffService {
    let client: APIClient

    func analytics(range: Int, visitor: String?) async throws -> AnalyticsResponse {
        try await client.get("admin/analytics", query: ["range": "\(range)", "user": visitor])
    }
}
