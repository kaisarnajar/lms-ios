import SwiftUI

/// The website's About page: the story, the facts, the mission, the people and the values.
struct AboutScreen: View {
    @Environment(Navigator.self) private var nav

    var body: some View {
        DetailScaffold("About us") {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ourStory
                    section("At a glance", kicker: "Darse Quran Academy") { AppCard { FactRows(facts: aboutAtAGlance) } }
                    section("Vision & Mission", kicker: "Our purpose") { visionAndMission }
                    section("Our Initiatives", kicker: "What we do") {
                        ForEach(aboutInitiatives, id: \.title) { initiativeCard($0) }
                    }
                    section(
                        "Our Foundation", kicker: "Leadership", description: "Established under the supervision of distinguished scholars."
                    ) { AboutFoundation() }
                    section("Our Values", kicker: "What we stand for") {
                        ForEach(aboutValues, id: \.label) { textCard($0.label, $0.value) }
                    }
                    VStack(spacing: 12) {
                        PrimaryButton("Meet our teachers") { nav.push(.teachers) }
                        GoldOutlineButton(text: "Contact us") { nav.push(.contact) }
                    }
                    .padding(20)
                }
                .padding(.bottom, 32)
            }
        }
    }

    private func section<Content: View>(
        _ title: String, kicker: String, description: String? = nil, @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(title: title, kicker: kicker, description: description)
            VStack(alignment: .leading, spacing: 12) { content() }.padding(.horizontal, 20).padding(.vertical, 14)
        }
        .padding(.top, 32)
    }

    private var ourStory: some View {
        HeroBox {
            VStack(spacing: 0) {
                Overline(text: "Who we are", color: Brand.goldLight)
                splitTitleText("Our Story", base: Brand.onHero, accent: Brand.goldLight)
                    .textStyle(Typo.headlineLarge)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 8).padding(.bottom, 14)
                Text(aboutOurStory).textStyle(Typo.bodyMedium).foregroundStyle(Brand.onHero.opacity(0.85)).multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 24).padding(.vertical, 32)
        }
    }

    @ViewBuilder
    private var visionAndMission: some View {
        Text(aboutVision).textStyle(Typo.bodyLarge).foregroundStyle(Scheme.onSurfaceVariant)
        textCard("Our Core Mission", aboutMission)
        AppCard {
            Text("Key Objectives").textStyle(Typo.titleLarge).foregroundStyle(Scheme.onSurface)
            points(aboutObjectives)
        }
        AppCard(padding: 20) {
            VStack(spacing: 0) {
                ArabicText(
                    text: "وَمَنْ أَحْسَنُ قَوْلًا مِّمَّن دَعَا إِلَى اللَّهِ وَعَمِلَ صَالِحًا وَقَالَ إِنَّنِي مِنَ الْمُسْلِمِينَ",
                    color: Scheme.primary, size: 24
                )
                Text("“And who is better in speech than one who calls to Allah, does righteousness, and says, ‘Indeed, I am of the Muslims.’”")
                    .textStyle(Typo.bodyMedium).foregroundStyle(Scheme.onSurface).multilineTextAlignment(.center)
                    .padding(.top, 12).padding(.bottom, 10)
                Overline(text: "Qur'an 41:33")
            }
            .frame(maxWidth: .infinity)
        }
    }

    private func textCard(_ title: String, _ text: String) -> some View {
        AppCard {
            Text(title).textStyle(Typo.titleLarge).foregroundStyle(Scheme.onSurface).padding(.bottom, 6)
            Text(text).textStyle(Typo.bodyMedium).foregroundStyle(Scheme.onSurfaceVariant)
        }
    }

    private func initiativeCard(_ initiative: Initiative) -> some View {
        AppCard {
            Text(initiative.title).textStyle(Typo.titleLarge).foregroundStyle(Scheme.onSurface).padding(.bottom, 6)
            Text(initiative.intro).textStyle(Typo.bodyMedium).foregroundStyle(Scheme.onSurfaceVariant)
            points(initiative.points)
            if let note = initiative.note { Text(note).textStyle(Typo.titleSmall).foregroundStyle(Scheme.primary).padding(.top, 10) }
        }
    }

    /// A list with the website's small gold dots.
    private func points(_ points: [String]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(points, id: \.self) { point in
                HStack(alignment: .top, spacing: 10) {
                    Circle().fill(Brand.gold).frame(width: 6, height: 6).padding(.top, 8).accessibilityHidden(true)
                    Text(point).textStyle(Typo.bodyMedium).foregroundStyle(Scheme.onSurface)
                }
            }
        }
        .padding(.top, 10)
    }
}
