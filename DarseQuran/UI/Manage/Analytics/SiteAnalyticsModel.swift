import Observation

@MainActor
@Observable
final class SiteAnalyticsModel {
    private(set) var range = 28
    private(set) var ranges: [Int] = []
    private(set) var report: Load<AnalyticsResponse> = .loading
    private(set) var visitor: AnalyticsVisitor?
    private(set) var visitorPages: Load<[VisitorPage]> = .loading
    @ObservationIgnored private let app: AppContainer
    @ObservationIgnored private var task: Task<Void, Never>?

    init(app: AppContainer) {
        self.app = app
        reload()
    }

    func selectRange(_ days: Int) {
        if days == range { return }
        range = days
        load()
    }

    func load() {
        report = .loading
        visitorPages = .loading
        reload()
    }

    @discardableResult
    func reload() -> Task<Void, Never> {
        request { model, result in
            model.report = result.toLoad()
            if let ranges = result.value?.ranges { model.ranges = ranges }
            model.visitorPages = Self.pages(result)
        }
    }

    // The report on screen stays up while this visitor's pages load, and if they fail.
    func openVisitor(_ visitor: AnalyticsVisitor) {
        self.visitor = visitor
        visitorPages = .loading
        request { model, result in model.visitorPages = Self.pages(result) }
    }

    func clearVisitor() { visitor = nil }

    @discardableResult
    private func request(_ apply: @escaping (SiteAnalyticsModel, ApiResult<AnalyticsResponse>) -> Void) -> Task<Void, Never> {
        task?.cancel()
        let app = self.app, range = self.range, key = visitor?.key
        let t = Task { [weak self] in
            let result = await mainApiCall { try await app.service(AnalyticsAPI.self).analytics(range: range, visitor: key) }
            if let self, !Task.isCancelled { apply(self, result) }
        }
        task = t
        return t
    }

    private static func pages(_ result: ApiResult<AnalyticsResponse>) -> Load<[VisitorPage]> {
        result.map { $0.visitorPages ?? [] }.toLoad()
    }
}
