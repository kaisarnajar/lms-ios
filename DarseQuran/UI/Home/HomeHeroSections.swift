import SwiftUI

// The top of the website's homepage: HomeHero.tsx (for visitors) and HomeDailyInspiration.tsx.

private let assurances = ["Live online classes", "Female teachers available", "Children and adults"]

/// What a visitor reads first: what the academy teaches, and where to start.
struct VisitorHero: View {
    let onCourses: () -> Void
    let onContact: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Overline(text: "Authentic Islamic education", color: Brand.goldLight)
            (Text("Online Quran classes with ") + Text("qualified teachers").foregroundStyle(Brand.goldLight))
                .textStyle(Typo.headlineLarge.with(size: 34, lineHeight: 38))
                .foregroundStyle(Brand.onHero)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 10)
            Text("Quran reading, Tajweed, Hifz, Arabic and Islamic studies in live online classes on Google Meet, for children and adults, step by step.")
                .textStyle(Typo.bodyLarge).foregroundStyle(Brand.onHero.opacity(0.8))
                .padding(.top, 14)
            PillButton(text: "Explore courses", background: Brand.goldSoft, foreground: Brand.onGold, fullWidth: true, height: 48, trailing: .forward, action: onCourses)
                .padding(.top, 20)
            PillButton(text: "Speak to an advisor", foreground: Brand.onHero, outline: .white.opacity(0.25), fullWidth: true, height: 48, action: onContact)
                .padding(.top, 10)
            VStack(alignment: .leading, spacing: 8) {
                ForEach(assurances, id: \.self) { text in
                    HStack(spacing: 8) {
                        Icon.check.image.font(.system(size: 13, weight: .semibold)).foregroundStyle(Brand.goldLight).frame(width: 18, height: 18)
                            .accessibilityHidden(true)
                        Text(text).textStyle(Typo.bodyMedium).foregroundStyle(Brand.onHeroMuted)
                    }
                }
            }
            .padding(.vertical, 22)
            SeekKnowledgeCard()
        }
        .padding(.top, 24).padding(.trailing, 12)
    }
}

/// The hero's quote card: the hadith the academy is built on, in gold on emerald, the same in light and dark.
private struct SeekKnowledgeCard: View {
    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 28, style: .continuous)
        VStack(spacing: 0) {
            LinearGradient(
                colors: [Brand.goldSoft.opacity(0.25), Brand.goldLight, Color(hex: 0xFFF3C4), Brand.goldLight, Brand.goldSoft.opacity(0.25)],
                startPoint: .leading, endPoint: .trailing
            )
            .frame(height: 6)
            VStack(spacing: 0) {
                Icon.courses.image.font(.system(size: 19)).foregroundStyle(Brand.goldLight)
                    .frame(width: 48, height: 48)
                    .background(Brand.goldLight.opacity(0.1), in: Circle())
                    .overlay(Circle().strokeBorder(Brand.goldLight.opacity(0.3), lineWidth: 1))
                    .padding(8)
                    .overlay(Circle().strokeBorder(Brand.goldLight.opacity(0.15), lineWidth: 1))
                    .accessibilityHidden(true)
                Overline(text: "Seek knowledge", color: Brand.goldLight).padding(.top, 8)
                ArabicText(text: "خَيْرُكُمْ مَنْ تَعَلَّمَ الْقُرْآنَ وَعَلَّمَهُ", color: Color(hex: 0xF6E7BD), size: 28).padding(.top, 20)
                GoldDivider(color: Brand.goldLight)
                Text("“The best among you are those who learn the Quran and teach it.”")
                    .textStyle(Typo.titleLarge.with(name: FontName.serifRegular, size: 18, lineHeight: 29))
                    .foregroundStyle(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
                Overline(text: "Sahih al-Bukhari · 5027", color: Brand.goldLight.opacity(0.7)).padding(.top, 16)
            }
            .frame(maxWidth: .infinity)
            .padding(28)
            .overlay(alignment: .topLeading) { CardCorner().padding(20) }
            .overlay(alignment: .bottomTrailing) { CardCorner().rotationEffect(.degrees(180)).padding(20) }
        }
        .background {
            ZStack {
                LinearGradient(colors: [Color(hex: 0x0F5A43), Brand.heroMid, Brand.heroDeep], startPoint: .topLeading, endPoint: .bottomTrailing)
                CrossPattern().fill(Brand.goldSoft.opacity(0.07))
            }
        }
        .clipShape(shape)
        .overlay(shape.strokeBorder(Brand.goldSoft.opacity(0.45), lineWidth: 1))
        .shadow(color: .black.opacity(0.35), radius: 14, x: 0, y: 10)
    }
}

/// The thin gold bracket in two corners of the quote card.
private struct CardCorner: View {
    var body: some View {
        Path { p in
            p.move(to: CGPoint(x: 0, y: 32))
            p.addArc(tangent1End: .zero, tangent2End: CGPoint(x: 32, y: 0), radius: 12)
            p.addLine(to: CGPoint(x: 32, y: 0))
        }
        .stroke(Brand.goldLight.opacity(0.25), lineWidth: 1)
        .frame(width: 32, height: 32)
        .accessibilityHidden(true)
    }
}

/// The website's "Daily wisdom": the verse or hadith of the day on a raised card with a gold band.
struct InspirationCard: View {
    let inspiration: Inspiration

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 24, style: .continuous)
        VStack(spacing: 0) {
            Overline(text: "Daily wisdom")
            Text("A moment of reflection").textStyle(Typo.headlineSmall).foregroundStyle(Scheme.onBackground)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 6).padding(.bottom, 16)
            VStack(spacing: 0) {
                LinearGradient(colors: [Brand.goldSoft.opacity(0.3), Brand.goldSoft, Brand.goldSoft.opacity(0.3)], startPoint: .leading, endPoint: .trailing)
                    .frame(height: 5)
                verse.padding(.horizontal, 20).padding(.vertical, 22)
            }
            .background(Scheme.surfaceContainerLowest)
            .clipShape(shape)
            .overlay(shape.strokeBorder(Brand.gold.opacity(0.25), lineWidth: 1))
        }
        .frame(maxWidth: .infinity)
    }

    private var verse: some View {
        VStack(spacing: 0) {
            Overline(text: inspiration.kind == "HADITH" ? "Hadith of the day" : "Verse of the day")
                .padding(.horizontal, 12).padding(.vertical, 5)
                .background(Scheme.primaryContainer, in: Capsule())
            // Nastaleeq's marks rise well above the cap height; leave them room.
            ArabicText(text: inspiration.arabicText, color: Scheme.primary, size: 25).padding(.top, 20)
            GoldDivider(color: Brand.gold)
            Text("“\(inspiration.englishTranslation)”")
                .textStyle(Typo.titleMedium.with(name: FontName.serifRegular, lineHeight: 26))
                .foregroundStyle(Scheme.onSurface)
                .multilineTextAlignment(.center)
            if let reference = inspiration.reference {
                Overline(text: reference, color: Scheme.onSurfaceVariant).multilineTextAlignment(.center).padding(.top, 14)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

/// The line, diamond, line between the Arabic and its translation.
private struct GoldDivider: View {
    let color: Color

    var body: some View {
        HStack(spacing: 12) {
            Rectangle().fill(color.opacity(0.35)).frame(width: 48, height: 1)
            Rectangle().fill(color).frame(width: 7, height: 7).rotationEffect(.degrees(45))
            Rectangle().fill(color.opacity(0.35)).frame(width: 48, height: 1)
        }
        .padding(.vertical, 18)
        .accessibilityHidden(true)
    }
}
