import SwiftUI

/// The website's course pictures: the first kind whose word is found in the category decides, so this order matters.
/// Icons from flaticon.com by Freepik, Magnific and HussainDev-Icon.
enum CourseKind: CaseIterable {
    case tajweed, seerah, arabic, hifz, quran, fiqh, tafsir, aqeedah, hadith, duas, islamic, other

    static func of(_ category: String) -> CourseKind {
        allCases.first { kind in kind.words.contains { category.localizedCaseInsensitiveContains($0) } } ?? .other
    }

    private var words: [String] {
        switch self {
        case .duas: ["duas", "adhkar"]
        case .other: []
        default: [String(describing: self)]
        }
    }

    var icon: String {
        switch self {
        case .tajweed: "CourseQuranTajweed"
        case .seerah: "CourseProphetsMosque"
        case .arabic: "CourseArabicLanguage"
        case .hifz: "CourseTasbih"
        case .quran: "CourseQuran"
        case .fiqh: "CourseScales"
        case .tafsir: "CourseTafsirBook"
        case .aqeedah: "CourseCrescent"
        case .hadith: "CourseHadist"
        case .duas: "CoursePrayingHands"
        case .islamic: "CourseKaaba"
        case .other: "CourseMosque"
        }
    }

    var glow: Color {
        switch self {
        case .tajweed, .hifz, .quran: Color(hex: 0x0D9488)
        case .tafsir, .hadith: Color(hex: 0xD97706)
        case .seerah, .islamic: Color(hex: 0x6366F1)
        case .arabic: Color(hex: 0x0284C7)
        case .fiqh: Color(hex: 0x4F46E5)
        case .aqeedah: Color(hex: 0xF43F5E)
        case .duas: Color(hex: 0x10B981)
        case .other: Color(hex: 0x64748B)
        }
    }
}

/// The dark picture over a course card: the category's icon in a ring, lit from behind.
struct CourseThumbnail: View {
    let category: String
    let height: CGFloat

    var body: some View {
        let kind = CourseKind.of(category)
        let ring = height * 0.62
        Image(kind.icon).resizable().scaledToFit()
            .foregroundStyle(.white)
            .frame(width: ring * 0.62, height: ring * 0.62)
            .frame(width: ring, height: ring)
            .background(.black.opacity(0.45), in: Circle())
            .overlay(Circle().strokeBorder(kind.glow.opacity(0.45), lineWidth: 2))
            .frame(maxWidth: .infinity).frame(height: height)
            .background {
                ZStack {
                    Color(hex: 0x0A1214)
                    GeometryReader { geo in
                        Rectangle().fill(RadialGradient(
                            stops: [.init(color: kind.glow.opacity(0.45), location: 0), .init(color: .clear, location: 0.85)],
                            center: .center, startRadius: 0, endRadius: geo.size.width / 2
                        ))
                    }
                }
            }
            .clipped()
            .accessibilityHidden(true)
    }
}

/// The website's level colours (services/course-display.ts).
func levelTone(_ level: String) -> Tone {
    switch level {
    case "Beginner": .warning
    case "Advanced": .success
    default: .neutral
    }
}

/// The gold category and the level under a course's picture.
struct CourseTags: View {
    let category: String
    let level: String

    var body: some View {
        HStack(spacing: 8) {
            Overline(text: category.trimmed.isEmpty ? "Course" : category).frame(maxWidth: .infinity, alignment: .leading)
            if !level.trimmed.isEmpty { StatusChip(level, tone: levelTone(level)) }
        }
    }
}

/// The languages classes are taught in (config/brand.ts teachingLanguages).
let teachingLanguages = "English, Urdu, Kashmiri"

struct Fact: Equatable {
    let label: String
    let value: String
}

/// What a parent checks first, in the website's words and order (components/courses/CourseKeyFacts.tsx).
func courseKeyFacts(_ course: Course) -> [Fact] {
    [
        Fact(label: "Starts", value: course.startDate.trimmed.isEmpty ? "To be announced" : formatCalendarDate(course.startDate)),
        Fact(label: "Duration", value: course.duration.trimmed.isEmpty ? "—" : course.duration),
        Fact(label: "Level", value: course.level.trimmed.isEmpty ? "All levels" : course.level),
        Fact(label: "Fee", value: courseFeeText(course)),
        Fact(label: "Enrollment fee", value: course.priceInrPaise > 0 ? rupees(course.priceInrPaise) : "Free"),
        Fact(label: "Class format", value: "Live online classes on Google Meet"),
        Fact(label: "Class size", value: "Small groups; one-to-one available"),
        Fact(label: "Languages", value: teachingLanguages),
        Fact(label: "Certificate", value: "Yes, on completion"),
        Fact(label: "Teacher", value: course.teacher?.name ?? "To be announced"),
    ]
}

/// Label and value lines, one under the other, as the website's fact lists.
struct FactRows: View {
    let facts: [Fact]

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(facts.enumerated()), id: \.offset) { i, fact in
                if i > 0 { HairlineDivider() }
                WeightedRow(weights: [0.72, 1], alignment: .top) {
                    Text(fact.label).textStyle(Typo.titleSmall).foregroundStyle(Scheme.onSurface)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(fact.value).textStyle(Typo.bodyMedium).foregroundStyle(Scheme.onSurfaceVariant)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.vertical, 10)
                .accessibilityElement(children: .combine)
            }
        }
    }
}
