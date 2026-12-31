import SwiftUI

// MARK: - bars

/// A detail screen's top bar: back arrow, title, optional actions (Android's BackTopBar).
struct BackTopBar<Actions: View>: View {
    let title: String
    let onBack: () -> Void
    @ViewBuilder var actions: () -> Actions

    init(_ title: String, onBack: @escaping () -> Void, @ViewBuilder actions: @escaping () -> Actions = { EmptyView() }) {
        self.title = title
        self.onBack = onBack
        self.actions = actions
    }

    var body: some View {
        HStack(spacing: 0) {
            IconButton(.back, label: "Back", action: onBack)
            Text(title)
                .textStyle(Typo.titleLarge)
                .foregroundStyle(Scheme.onSurface)
                .lineLimit(1)
                .truncationMode(.tail)
                .padding(.leading, 4)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 8)
            HStack(spacing: 0) { actions() }.padding(.trailing, 4)
        }
        .frame(minHeight: 64) // grows with large text sizes instead of clipping the title
        .padding(.leading, 4)
        .background(Scheme.background)
    }
}

/// A tab's top bar: centred title, optional actions (Android's TabTopBar).
struct TabTopBar<Actions: View>: View {
    let title: String
    @ViewBuilder var actions: () -> Actions

    init(_ title: String, @ViewBuilder actions: @escaping () -> Actions = { EmptyView() }) {
        self.title = title
        self.actions = actions
    }

    var body: some View {
        ZStack {
            Text(title).textStyle(Typo.titleLarge).foregroundStyle(Scheme.onSurface).accessibilityAddTraits(.isHeader)
            HStack { Spacer(); HStack(spacing: 0) { actions() }.padding(.trailing, 4) }
        }
        .frame(minHeight: 64) // grows with large text sizes instead of clipping the title
        .frame(maxWidth: .infinity)
        .background(Scheme.background)
    }
}

/// A 48pt round icon button with a VoiceOver label (Material IconButton).
struct IconButton: View {
    let icon: Icon
    let label: String
    var tint: Color = Scheme.onSurface
    var size: CGFloat = 22
    let action: () -> Void

    init(_ icon: Icon, label: String, tint: Color = Scheme.onSurface, size: CGFloat = 22, action: @escaping () -> Void) {
        self.icon = icon
        self.label = label
        self.tint = tint
        self.size = size
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            icon.image
                .font(.system(size: size, weight: .medium))
                .foregroundStyle(tint)
                .frame(width: 48, height: 48)
                .contentShape(Circle())
        }
        .buttonStyle(PressableStyle(shape: Circle()))
        .accessibilityLabel(label)
    }
}

/// The ripple Android draws on press, as a light overlay.
struct PressableStyle<S: Shape>: ButtonStyle {
    var shape: S
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .overlay(shape.fill(Scheme.onSurface.opacity(configuration.isPressed ? 0.1 : 0)))
            .contentShape(shape)
    }
}

extension PressableStyle where S == Rectangle {
    init() { shape = Rectangle() }
}

// MARK: - structure

/// The website's SplitSectionTitle: the last word in gold ("Our **Courses**"), the rest in the text colour.
func splitTitle(_ title: String) -> (lead: String, accent: String) {
    let words = title.trimmed
    guard let cut = words.lastIndex(of: " "), cut > words.startIndex else { return ("", words) }
    return (String(words[...cut]), String(words[words.index(after: cut)...]))
}

/// A title's Text with its last word in [accent].
func splitTitleText(_ title: String, base: Color, accent: Color) -> Text {
    let parts = splitTitle(title)
    return Text(parts.lead).foregroundStyle(base) + Text(parts.accent).foregroundStyle(accent)
}

/// The website's section heading: a gold kicker, the serif title, an optional description and a "See all" button.
struct SectionHeader: View {
    let title: String
    var kicker: String? = nil
    var description: String? = nil
    var action: String? = nil
    var onAction: (() -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let kicker { Overline(text: kicker).padding(.bottom, 4) }
            titleRow
            if let description {
                Text(description).textStyle(Typo.bodyMedium).foregroundStyle(Scheme.onSurfaceVariant).padding(.top, 6)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Spacing.screen)
    }

    private var titleRow: some View {
        HStack(alignment: .center) {
            splitTitleText(title, base: Scheme.onBackground, accent: Brand.gold)
                .styled(Typo.sectionTitle)
                .lineSpacing(Typo.sectionTitle.lineSpacing)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
                .accessibilityLabel(title)
            if let action, let onAction {
                Button(action: onAction) {
                    HStack(spacing: 4) {
                        Text(action).textStyle(Typo.labelLarge)
                        Icon.forward.image.font(.system(size: 13, weight: .semibold))
                    }
                    .foregroundStyle(Scheme.primary)
                    .padding(.horizontal, 12).frame(minHeight: 40)
                }
                .buttonStyle(PressableStyle(shape: Capsule()))
            }
        }
        .frame(minHeight: 40)
    }
}

struct GoldRule: View {
    var width: CGFloat = 36
    var body: some View {
        RoundedRectangle(cornerRadius: 2).fill(Brand.goldSoft).frame(width: width, height: 3)
    }
}

struct Overline: View {
    let text: String
    var color: Color = Brand.gold
    var body: some View {
        Text(text.uppercased()).textStyle(Typo.overline).foregroundStyle(color)
    }
}

/// Card: white surface, hairline outline and a soft shadow, like the website's card-elevated (Android's AppCard).
struct AppCard<Content: View>: View {
    var padding: CGFloat = Spacing.card
    var color: Color = Scheme.surfaceContainerLowest
    var onClick: (() -> Void)? = nil
    @ViewBuilder var content: () -> Content

    init(padding: CGFloat = Spacing.card, color: Color = Scheme.surfaceContainerLowest, onClick: (() -> Void)? = nil, @ViewBuilder content: @escaping () -> Content) {
        self.padding = padding
        self.color = color
        self.onClick = onClick
        self.content = content
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
        let card = VStack(alignment: .leading, spacing: 0) { content() }
            .environment(\.fieldSurface, color)
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(color, in: shape)
            .overlay(shape.strokeBorder(Brand.outlineSoft, lineWidth: 1))
            .clipShape(shape)
            .shadow(color: Brand.cardShadow, radius: 3, x: 0, y: 1.5)
        if let onClick {
            Button(action: onClick) { card }.buttonStyle(CardPressStyle())
        } else {
            card
        }
    }
}

/// A gold icon on a soft ivory tile (the website's feature and hub tiles).
struct IconTile: View {
    let icon: Icon

    var body: some View {
        icon.image.font(.system(size: 21)).foregroundStyle(Brand.gold)
            .frame(width: 44, height: 44)
            .background(Scheme.primaryContainer, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .accessibilityHidden(true)
    }
}

/// The website's gold-edged pill for a section's own invitation ("Ask a question").
struct GoldOutlineButton: View {
    let text: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(text).textStyle(Typo.labelLarge).foregroundStyle(Brand.gold)
                .frame(maxWidth: .infinity, minHeight: 48)
                .overlay(Capsule().strokeBorder(Brand.gold, lineWidth: 1.5))
                .contentShape(Capsule())
        }
        .buttonStyle(PressableStyle(shape: Capsule()))
    }
}

/// A question or topic that opens to show its text, with the website's round gold plus and minus.
struct ExpandableRow<Content: View>: View {
    let title: String
    let open: Bool
    let onToggle: () -> Void
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button { withAnimation(.easeOut(duration: 0.2)) { onToggle() } } label: {
                HStack(spacing: 12) {
                    Text(title).textStyle(Typo.titleMedium).foregroundStyle(Scheme.onSurface)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    (open ? Icon.remove : Icon.add).image.font(.system(size: 14, weight: .semibold)).foregroundStyle(Brand.gold)
                        .frame(width: 34, height: 34)
                        .background(Scheme.primaryContainer, in: Circle())
                        .overlay(Circle().strokeBorder(Brand.gold.opacity(0.4), lineWidth: 1))
                }
                .padding(.vertical, 14)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityValue(open ? "Expanded" : "Collapsed")
            if open {
                VStack(alignment: .leading, spacing: 0) { content() }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, 12)
                    .transition(.opacity)
            }
        }
    }
}

/// A card's press feedback: a faint overlay, kept inside the rounded corners.
struct CardPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .overlay(RoundedRectangle(cornerRadius: Radius.card, style: .continuous).fill(Scheme.onSurface.opacity(configuration.isPressed ? 0.06 : 0)))
            .contentShape(RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
    }
}

/// The emerald gradient of the website's heroes, corner to corner.
var heroGradient: LinearGradient {
    LinearGradient(colors: [Brand.hero, Brand.heroMid, Brand.heroDeep], startPoint: .topLeading, endPoint: .bottomTrailing)
}

/// The website's emerald hero: the gradient, its faint pattern of crosses and a gold hairline at its foot.
struct HeroBox<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                ZStack(alignment: .bottom) {
                    heroGradient
                    CrossPattern().fill(Brand.goldSoft.opacity(0.08))
                    LinearGradient(colors: [.clear, Brand.goldSoft.opacity(0.8), .clear], startPoint: .leading, endPoint: .trailing)
                        .frame(height: 1)
                }
                .clipped() // the pattern's last row stays inside the band
            }
    }
}

/// The website's .pattern-islamic: 10pt crosses, 30pt apart.
struct CrossPattern: Shape {
    func path(in rect: CGRect) -> Path {
        let step: CGFloat = 30, arm: CGFloat = 10, stroke: CGFloat = 2, inset = (arm - stroke) / 2
        var path = Path()
        for y in stride(from: 0, to: rect.height, by: step) {
            for x in stride(from: 0, to: rect.width, by: step) {
                path.addRect(CGRect(x: x + inset, y: y, width: stroke, height: arm))
                path.addRect(CGRect(x: x, y: y + inset, width: inset, height: stroke))
                path.addRect(CGRect(x: x + inset + stroke, y: y + inset, width: inset, height: stroke))
            }
        }
        return path
    }
}

// MARK: - status

enum Tone { case success, warning, danger, info, neutral }

extension Tone {
    var colors: (background: Color, foreground: Color) {
        switch self {
        case .success: (Brand.successContainer, Brand.success)
        case .warning: (Brand.warningContainer, Brand.warning)
        case .danger: (Brand.dangerContainer, Brand.danger)
        case .info: (Brand.infoContainer, Brand.info)
        case .neutral: (Scheme.surfaceContainerHigh, Scheme.onSurfaceVariant)
        }
    }
}

struct StatusChip: View {
    let label: String
    let tone: Tone

    init(_ label: String, tone: Tone) {
        self.label = label
        self.tone = tone
    }

    var body: some View {
        Text(label)
            .textStyle(Typo.labelMedium)
            .foregroundStyle(tone.colors.foreground)
            .lineLimit(1)
            .padding(.horizontal, 10).padding(.vertical, 4)
            .background(tone.colors.background, in: Capsule())
            .overlay(Capsule().strokeBorder(tone.colors.foreground.opacity(0.15), lineWidth: 1))
    }
}

/// What a status belongs to, where the website words the same status differently.
enum StatusKind { case enrollment, payment, order, waiver, review }

/// Enrollment / payment / order status → label and tone.
func statusLabel(_ status: String, kind: StatusKind = .enrollment) -> (String, Tone) {
    switch status.lowercased() {
    // Enrolments, as the website's enrollments.ts words and colours them
    case "active": return ("Active", .info)
    case "completed": return ("Completed", .success)
    case "pending_approval": return ("Awaiting approval", .warning)
    case "awaiting_enrollment_fee": return ("Awaiting enrollment fee", .warning)
    default: return recordStatusLabel(status, kind)
    }
}

/// Payments, book orders, waivers and reviews.
private func recordStatusLabel(_ status: String, _ kind: StatusKind) -> (String, Tone) {
    switch status.lowercased() {
    case "pending_verification": return ("Pending Verification", .warning)
    case "pending":
        let label = switch kind {
        case .waiver: "Pending Review"
        case .review: "Pending approval"
        default: "Pending"
        }
        return (label, .warning)
    case "approved": return ("Approved", .success)
    case "rejected": return ("Rejected", .danger)
    // A declined fee payment reads "Rejected" on the website; a declined book order "Declined".
    case "declined": return (kind == .order ? "Declined" : "Rejected", .danger)
    case "shipped": return ("Shipped", .info)
    case "refunded": return ("Refunded", .neutral)
    default: return (titleCase(status), .neutral)
    }
}

/// Fee submissions, book orders and waiver requests (any case): waiting is amber, approved green, shipped blue,
/// refused red (StatusTones.kt).
func orderStatusTone(_ status: String?) -> Tone {
    switch (status ?? "").lowercased() {
    case "pending", "pending_verification": .warning
    case "approved": .success
    case "shipped": .info
    case "rejected", "declined": .danger
    default: .neutral // refunded, cancelled, unknown
    }
}

/// Course status, as the website's CourseStatusBadge colours it.
func courseStatusTone(_ status: String) -> Tone {
    switch status {
    case "PUBLISHED": .info
    case "ONGOING": .success
    case "ON_HOLD", "COMING_SOON": .warning
    default: .neutral
    }
}

// MARK: - states

struct LoadingBox: View {
    var height: CGFloat? = nil
    var body: some View {
        ProgressView()
            .tint(Scheme.primary)
            .controlSize(.large)
            .frame(maxWidth: .infinity, maxHeight: height == nil ? .infinity : nil)
            .frame(height: height)
    }
}

/// An icon in a soft circle, a title, a message and an optional button: empty and error states (Android's MessageState).
struct MessageState: View {
    let icon: Icon
    let title: String
    var message: String? = nil
    var action: String? = nil
    var onAction: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Circle().fill(Scheme.primaryContainer).frame(width: 72, height: 72)
                icon.image.font(.system(size: 30, weight: .regular)).foregroundStyle(Brand.gold)
            }
            .accessibilityHidden(true)
            Spacer().frame(height: 16)
            Text(title).textStyle(Typo.titleLarge).foregroundStyle(Scheme.onSurface).multilineTextAlignment(.center)
            if let message {
                Spacer().frame(height: 6)
                Text(message).textStyle(Typo.bodyMedium).foregroundStyle(Scheme.onSurfaceVariant).multilineTextAlignment(.center)
            }
            if let action, let onAction {
                Spacer().frame(height: 20)
                CtaButton(action, fullWidth: false, action: onAction)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 32).padding(.vertical, 48)
    }
}

struct ErrorState: View {
    let message: String
    let onRetry: () -> Void
    var body: some View {
        MessageState(icon: .cloudOff, title: "Couldn't load this", message: message, action: "Try again", onAction: onRetry)
    }
}

struct EmptyState: View {
    let title: String
    var message: String? = nil
    var action: String? = nil
    var onAction: (() -> Void)? = nil
    var body: some View {
        MessageState(icon: .inbox, title: title, message: message, action: action, onAction: onAction)
    }
}

/// Grey rounded blocks that pulse while a list loads (Android's SkeletonList).
struct SkeletonList: View {
    var rows: Int = 5
    var rowHeight: CGFloat = 88
    @State private var dim = false

    var body: some View {
        VStack(spacing: 14) {
            ForEach(0..<rows, id: \.self) { _ in
                RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
                    .fill(Scheme.surfaceContainerHigh)
                    .frame(height: rowHeight)
            }
        }
        .opacity(dim ? 0.8 : 0.35)
        .padding(Spacing.screen)
        .onAppear { withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) { dim = true } }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Loading")
    }
}

/// A rounded grey block for custom skeletons.
struct SkeletonBlock: View {
    var width: CGFloat? = nil
    var height: CGFloat
    var radius: CGFloat = Radius.card
    var body: some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous).fill(Scheme.surfaceContainerHigh).frame(width: width, height: height)
    }
}

/// Renders a [Load] with the standard loading and error states (Android's LoadContent).
struct LoadContent<T, Content: View>: View {
    let state: Load<T>
    let onRetry: () -> Void
    @ViewBuilder var content: (T) -> Content

    var body: some View {
        switch state {
        case .loading: SkeletonList()
        case .failed(let message): ErrorState(message: message, onRetry: onRetry)
        case .ready(let value): content(value)
        }
    }
}

// MARK: - content

/// Arabic text set in the website's Indo-Pak Nastaleeq, right to left, centred.
struct ArabicText: View {
    let text: String
    var color: Color = Scheme.onSurface
    var size: CGFloat = 26

    var body: some View {
        let style = Typo.arabic.with(size: size, lineHeight: size * 2)
        Text(text)
            .textStyle(style)
            .foregroundStyle(color)
            .multilineTextAlignment(.center)
            .environment(\.layoutDirection, .rightToLeft)
            .frame(maxWidth: .infinity)
    }
}

/// Price with the MRP struck through when it is higher.
struct PriceLine: View {
    let pricePaise: Int
    var mrpPaise: Int? = nil

    var body: some View {
        HStack(alignment: .lastTextBaseline, spacing: 6) {
            Text(rupees(pricePaise)).textStyle(Typo.titleMedium).foregroundStyle(Scheme.primary)
            if let mrp = mrpPaise, mrp > pricePaise {
                Text(rupees(mrp)).textStyle(Typo.bodySmall).strikethrough().foregroundStyle(Scheme.onSurfaceVariant)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// The website's primary button: emerald with white text, 52pt tall, full width (Android's PrimaryButton).
struct PrimaryButton: View {
    let text: String
    var enabled: Bool = true
    var loading: Bool = false
    let action: () -> Void

    init(_ text: String, enabled: Bool = true, loading: Bool = false, action: @escaping () -> Void) {
        self.text = text
        self.enabled = enabled
        self.loading = loading
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            ZStack {
                if loading { ProgressView().tint(Brand.onCta) } else { Text(text).textStyle(Typo.labelLarge) }
            }
            .frame(maxWidth: .infinity, minHeight: 52)
        }
        .buttonStyle(FilledStyle(background: Brand.cta, foreground: Brand.onCta, radius: Radius.input))
        .disabled(!enabled || loading)
        .accessibilityLabel(loading ? "\(text), in progress" : text)
    }
}

/// Material's filled Button (pill), emerald with white text, as MessageState's action.
struct CtaButton: View {
    let text: String
    var fullWidth: Bool = false
    let action: () -> Void

    init(_ text: String, fullWidth: Bool = false, action: @escaping () -> Void) {
        self.text = text
        self.fullWidth = fullWidth
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Text(text).textStyle(Typo.labelLarge)
                .padding(.horizontal, 24)
                .frame(maxWidth: fullWidth ? .infinity : nil, minHeight: 40)
        }
        .buttonStyle(FilledStyle(background: Brand.cta, foreground: Brand.onCta, radius: 20))
    }
}

/// Outlined button, 52pt tall, full width (Android's SecondaryButton).
struct SecondaryButton: View {
    let text: String
    var enabled: Bool = true
    var icon: Icon? = nil
    var logo: String? = nil
    let action: () -> Void

    init(_ text: String, enabled: Bool = true, icon: Icon? = nil, logo: String? = nil, action: @escaping () -> Void) {
        self.text = text
        self.enabled = enabled
        self.icon = icon
        self.logo = logo
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: logo == nil ? 8 : 10) {
                if let logo { Image(logo).resizable().scaledToFit().frame(width: 20, height: 20) }
                if let icon { icon.image.font(.system(size: 16, weight: .medium)) }
                Text(text).textStyle(Typo.labelLarge)
            }
            .foregroundStyle(enabled ? Scheme.primary : Scheme.onSurface.opacity(0.38))
            .frame(maxWidth: .infinity, minHeight: 52)
            .overlay(RoundedRectangle(cornerRadius: Radius.input).strokeBorder(enabled ? Scheme.outline : Scheme.onSurface.opacity(0.12), lineWidth: 1))
            .contentShape(RoundedRectangle(cornerRadius: Radius.input))
        }
        .buttonStyle(PressableStyle(shape: RoundedRectangle(cornerRadius: Radius.input)))
        .disabled(!enabled)
    }
}

/// Material's TextButton: primary-coloured label, no frame.
struct TextButton: View {
    let text: String
    var icon: Icon? = nil
    var color: Color = Scheme.primary
    let action: () -> Void

    init(_ text: String, icon: Icon? = nil, color: Color = Scheme.primary, action: @escaping () -> Void) {
        self.text = text
        self.icon = icon
        self.color = color
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                if let icon { icon.image.font(.system(size: 15, weight: .medium)) }
                Text(text).textStyle(Typo.labelLarge)
            }
            .foregroundStyle(color)
            .padding(.horizontal, 12)
            .frame(minHeight: 40)
        }
        .buttonStyle(PressableStyle(shape: Capsule()))
    }
}

/// A filled button with Material's disabled look (onSurface at 12% / 38%).
struct FilledStyle: ButtonStyle {
    var background: Color
    var foreground: Color
    var radius: CGFloat
    @Environment(\.isEnabled) private var enabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(enabled ? foreground : Scheme.onSurface.opacity(0.38))
            .background(enabled ? background : Scheme.onSurface.opacity(0.12), in: RoundedRectangle(cornerRadius: radius))
            .overlay(RoundedRectangle(cornerRadius: radius).fill(Color.black.opacity(configuration.isPressed ? 0.08 : 0)))
            .contentShape(RoundedRectangle(cornerRadius: radius))
    }
}

/// Inline banner: info, warning or error message inside a screen.
struct Banner: View {
    let text: String
    var tone: Tone = .info
    var icon: Icon? = nil

    init(_ text: String, tone: Tone = .info, icon: Icon? = nil) {
        self.text = text
        self.tone = tone
        self.icon = icon
    }

    var body: some View {
        let colors = tone == .neutral ? Tone.info.colors : tone.colors
        HStack(alignment: .center, spacing: 10) {
            if let icon { icon.image.font(.system(size: 18)).foregroundStyle(colors.foreground) }
            Text(text).textStyle(Typo.bodyMedium).foregroundStyle(colors.foreground).frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(14)
        .background(colors.background, in: RoundedRectangle(cornerRadius: Radius.input))
    }
}

/// A thin divider in the outline-variant colour.
struct HairlineDivider: View {
    var body: some View { Rectangle().fill(Scheme.outlineVariant).frame(height: 1) }
}
