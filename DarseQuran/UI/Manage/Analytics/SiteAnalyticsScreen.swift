import SwiftUI

/// /admin/analytics: Google Analytics numbers for the website.
struct SiteAnalyticsScreen: View {
    var body: some View {
        WithModel({ SiteAnalyticsModel(app: $0) }) { SiteAnalyticsContent(model: $0) }
    }
}

private struct SiteAnalyticsContent: View {
    let model: SiteAnalyticsModel

    var body: some View {
        ManageScaffold("Site analytics") {
            VStack(spacing: 0) {
                if !model.ranges.isEmpty, model.report.value?.configured != false {
                    FilterChips(options: model.ranges.map { FilterOption("\($0)", "\($0) days") }, selected: "\(model.range)") {
                        if let days = $0.flatMap(Int.init) { model.selectRange(days) }
                    }
                    .padding(.horizontal, Spacing.screen)
                    .padding(.vertical, 4)
                }
                LoadContent(state: model.report, onRetry: { model.load() }) { response in
                    if response.configured, let report = response.report {
                        AnalyticsReportView(report: report, model: model)
                    } else {
                        MessageState(
                            icon: .insights, title: "Google Analytics is not connected",
                            message: "Visitor numbers will show here once Google Analytics is set up on the website."
                        )
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
        }
    }
}

private struct AnalyticsReportView: View {
    let report: AnalyticsReport
    let model: SiteAnalyticsModel

    private var figures: [MoneyFigure] {
        [
            MoneyFigure("Active users", formatCount(report.summary.activeUsers)),
            MoneyFigure("Sessions (visits)", formatCount(report.summary.sessions)),
            MoneyFigure("Page views", formatCount(report.summary.pageViews)),
            MoneyFigure("New users", formatCount(report.summary.newUsers)),
        ]
    }

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Google Analytics 4 · last \(model.range) days.").textStyle(Typo.bodySmall).foregroundStyle(Scheme.onSurfaceVariant)
                    MoneyFigureGrid(figures: figures)
                    pages
                    visitors
                    if let visitor = model.visitor { visitorPages(visitor).id("visitorPages") }
                    audience
                }
                .padding(.horizontal, Spacing.screen)
                .padding(.top, 8)
                .padding(.bottom, 96)
            }
            .refreshable { await model.reload().value }
            .onChange(of: model.visitor?.key) { _, key in
                if key != nil { withAnimation { scroll.scrollTo("visitorPages", anchor: .top) } }
            }
        }
    }

    private var pages: some View {
        DetailCard("Most visited pages") {
            AnalyticsTable(headers: ["Page", "Views", "Users"], rows: report.pages, empty: "No page views in this period.") { page in
                AnalyticsRow(numbers: [page.views, page.users]) { PathText(path: page.path) }
            }
        }
    }

    private var visitors: some View {
        DetailCard("Visitors") {
            AnalyticsTable(headers: ["Visitor", "Sessions", "Page views"], rows: report.visitors, empty: "No visits in this period.") { visitor in
                if visitor.signedIn {
                    Button { model.openVisitor(visitor) } label: { visitorRow(visitor) }
                        .buttonStyle(.plain)
                        .accessibilityHint("Shows the pages they viewed")
                } else {
                    visitorRow(visitor)
                }
            }
        }
    }

    private func visitorRow(_ visitor: AnalyticsVisitor) -> some View {
        AnalyticsRow(numbers: [visitor.sessions, visitor.pageViews]) {
            Text(visitor.displayName).textStyle(Typo.bodyMedium).fontWeight(visitor.signedIn ? .medium : .regular)
                .foregroundStyle(visitor.signedIn ? Scheme.primary : Scheme.onSurfaceVariant)
            if visitor.name != nil, let email = visitor.email {
                Text(email).textStyle(Typo.bodySmall).foregroundStyle(Scheme.onSurfaceVariant)
            }
        }
        .frame(minHeight: 48)
        .contentShape(Rectangle())
    }

    private func visitorPages(_ visitor: AnalyticsVisitor) -> some View {
        DetailCard("Pages viewed by \(visitor.displayName)") {
            TextButton("Clear visitor filter") { model.clearVisitor() }.padding(.leading, -12)
            LoadContent(state: model.visitorPages, onRetry: { model.openVisitor(visitor) }) { viewed in
                AnalyticsTable(headers: ["Page", "Views"], rows: viewed, empty: "No page views for this visitor in the selected period.") { page in
                    AnalyticsRow(numbers: [page.views]) { PathText(path: page.path) }
                }
            }
        }
    }

    private var audience: some View {
        DetailCard("Country and device") {
            AnalyticsTable(headers: ["Country", "Sessions"], rows: report.audience, empty: "No audience data in this period.") { row in
                AnalyticsRow(numbers: [row.sessions]) {
                    Text(row.country).textStyle(Typo.bodyMedium).foregroundStyle(Scheme.onSurface)
                    Text(row.device.prefix(1).uppercased() + row.device.dropFirst()).textStyle(Typo.bodySmall).foregroundStyle(Scheme.onSurfaceVariant)
                }
            }
        }
    }
}

// MARK: - tables

private struct AnalyticsTable<Row: Hashable, Content: View>: View {
    let headers: [String]
    let rows: [Row]
    let empty: String
    @ViewBuilder let row: (Row) -> Content

    var body: some View {
        if rows.isEmpty {
            Text(empty).textStyle(Typo.bodyMedium).foregroundStyle(Scheme.onSurfaceVariant)
        } else {
            VStack(spacing: 0) {
                HStack(alignment: .bottom, spacing: 0) {
                    Text(headers[0]).textStyle(Typo.labelSmall).frame(maxWidth: .infinity, alignment: .leading)
                    ForEach(headers.dropFirst(), id: \.self) { NumberCell(text: $0, style: Typo.labelSmall) }
                }
                .foregroundStyle(Scheme.onSurfaceVariant)
                .padding(.bottom, 8)
                ForEach(rows, id: \.self) {
                    ManageDivider()
                    row($0)
                }
            }
        }
    }
}

private struct AnalyticsRow<First: View>: View {
    let numbers: [Int]
    @ViewBuilder let first: First

    var body: some View {
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 0) { first }.frame(maxWidth: .infinity, alignment: .leading)
            ForEach(numbers.indices, id: \.self) { NumberCell(text: formatCount(numbers[$0]), style: Typo.bodyMedium) }
        }
        .foregroundStyle(Scheme.onSurface)
        .padding(.vertical, 10)
        .accessibilityElement(children: .combine)
    }
}

private struct NumberCell: View {
    let text: String
    let style: AppTextStyle

    var body: some View {
        Text(text).textStyle(style).multilineTextAlignment(.trailing).padding(.leading, 8).frame(width: 76, alignment: .trailing)
    }
}

private struct PathText: View {
    let path: String

    var body: some View {
        Text(path).textStyle(Typo.bodySmall.with(name: "Menlo-Regular")).lineLimit(2).truncationMode(.tail)
    }
}
