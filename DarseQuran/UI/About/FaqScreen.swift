import SwiftUI

/// The website's /faq: how classes, fees and enrollment work. One answer is open at a time.
struct FaqScreen: View {
    @Environment(Navigator.self) private var nav
    @State private var open: String?

    var body: some View {
        DetailScaffold("Questions & answers") {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text("How our online classes, fees and enrollment work.")
                        .textStyle(Typo.bodyLarge).foregroundStyle(Scheme.onSurfaceVariant)
                        .padding(.horizontal, 20)
                    ForEach(faqGroups, id: \.heading) { group in
                        SectionHeader(title: group.heading).padding(.top, 24)
                        card(group)
                    }
                    GoldOutlineButton(text: "Contact us") { nav.push(.contact) }.padding(.horizontal, 20).padding(.top, 24)
                }
                .padding(.bottom, 32)
            }
        }
    }

    private func card(_ group: FaqGroup) -> some View {
        AppCard(padding: 0) {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(group.items.enumerated()), id: \.offset) { i, faq in
                    if i > 0 { HairlineDivider() }
                    ExpandableRow(title: faq.question, open: open == faq.question, onToggle: { open = open == faq.question ? nil : faq.question }) {
                        Text(faq.answer).textStyle(Typo.bodyMedium).foregroundStyle(Scheme.onSurfaceVariant)
                    }
                }
            }
            .padding(.horizontal, 16)
        }
        .padding(.horizontal, 20).padding(.vertical, 12)
    }
}
