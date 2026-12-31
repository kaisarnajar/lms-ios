import SwiftUI

// The website's homepage sections that introduce the academy (FeatureCards, HomeAbout, ExperienceBanner, LearnAccordion).
// Visitors see them; Home leaves them out for a signed-in student.

private struct Feature {
    let title: String
    let description: String
    let icon: Icon
}

private let features = [
    Feature(
        title: "Flexible class schedule",
        description: "Our classes are designed to fit around your work, studies, and family commitments.", icon: .schedule
    ),
    Feature(
        title: "Qualified teachers",
        description: "Experienced instructors in Quran recitation, Tajweed, Hifz, Arabic, and Islamic studies.", icon: .school
    ),
    Feature(
        title: "Learn online",
        description: "Join live classes from home—structured programs for students in India and around the world.", icon: .laptop
    ),
    Feature(
        title: "Authentic curriculum",
        description: "Rooted in classical Sunni scholarship—with clear teaching, revision, and steady progress.", icon: .courses
    ),
    Feature(
        title: "Fatwa and library",
        description: "Ask scholars through our Fatwa section and explore the digital library for ongoing study.", icon: .help
    ),
    Feature(
        title: "Earn certificates", description: "Receive completion certificates upon finishing structured programs.", icon: .verified
    ),
]

/// "Our Excellence": why study here, one row per reason.
struct ExcellenceSection: View {
    var body: some View {
        SectionHeader(title: "Our Excellence", kicker: "Why choose us").padding(.top, 32)
        AppCard {
            ForEach(Array(features.enumerated()), id: \.offset) { i, feature in
                if i > 0 { HairlineDivider().padding(.vertical, 14) }
                HStack(alignment: .top, spacing: 14) {
                    IconTile(icon: feature.icon)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(feature.title).textStyle(Typo.titleMedium).foregroundStyle(Scheme.onSurface)
                        Text(feature.description).textStyle(Typo.bodySmall).foregroundStyle(Scheme.onSurfaceVariant)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .padding(.horizontal, 20).padding(.vertical, 14)
    }
}

/// "About us" on emerald, then the gold "5+ years of experience" band under it.
struct AboutAcademySection: View {
    let onAbout: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            HeroBox {
                VStack(spacing: 0) {
                    Overline(text: "Who we are", color: Brand.goldLight)
                    splitTitleText("About us", base: Brand.onHero, accent: Brand.goldLight)
                        .textStyle(Typo.headlineLarge)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.top, 8)
                    Text("An online platform for structured Quran and Islamic studies—with qualified teachers, classes generally after Isha salah, and structured progress through each course.")
                        .textStyle(Typo.bodyLarge).foregroundStyle(Brand.onHero.opacity(0.8))
                        .multilineTextAlignment(.center)
                        .padding(.top, 16).padding(.bottom, 20)
                    PillButton(text: "Discover our story", background: Brand.goldSoft, foreground: Brand.onGold, action: onAbout)
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 24).padding(.vertical, 36)
            }
            HStack(spacing: 12) {
                Icon.sparkles.image.font(.system(size: 20)).accessibilityHidden(true)
                Text("5+ years of experience").textStyle(Typo.headlineSmall)
            }
            .foregroundStyle(Brand.onGold)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .background(LinearGradient(colors: [FixedColors.bandEdge, Brand.goldSoft, FixedColors.bandEdge], startPoint: .leading, endPoint: .trailing))
        }
        .padding(.top, 32)
    }
}

private let learningAreas = [
    ("Quran Recitation (Nazira)", "Build fluent reading from the Arabic script with correct pronunciation and steady progress."),
    ("Tajweed & Memorization", "Apply rules of Tajweed and structured Hifz plans with regular revision and teacher feedback."),
    ("Arabic & Islamic Studies", "Understand the language of the Quran and core Islamic knowledge—Aqeedah, Fiqh, and Seerah."),
    ("Group Classes", "Join live online group sessions with fellow students—structured lessons, teacher guidance, and a supportive learning community."),
]

/// "What you'll learn": one open at a time, the first to begin with.
struct LearningAreasSection: View {
    let onCourses: () -> Void
    @State private var open: Int? = 0

    var body: some View {
        SectionHeader(title: "What you'll learn", kicker: "Learning areas").padding(.top, 32)
        AppCard(padding: 0) {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(learningAreas.enumerated()), id: \.offset) { i, area in
                    if i > 0 { HairlineDivider() }
                    ExpandableRow(title: area.0, open: open == i, onToggle: { open = open == i ? nil : i }) {
                        Text(area.1).textStyle(Typo.bodyMedium).foregroundStyle(Scheme.onSurfaceVariant)
                        TextButton("Start learning →", action: onCourses).padding(.leading, -12)
                    }
                }
            }
            .padding(.horizontal, 16)
        }
        .padding(.horizontal, 20).padding(.vertical, 14)
    }
}
