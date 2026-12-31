import SwiftUI

// The website's cards for articles, fatwas, books to read, announcements and teachers, on Home and in Explore.

private let coverRatio: CGFloat = 16 / 10
private let wideRatio: CGFloat = 16 / 9

/// A topic or category in a soft pill (the website's rounded accent-muted tag).
struct TopicPill: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        if !text.trimmed.isEmpty {
            Text(text).textStyle(Typo.labelMedium).foregroundStyle(Scheme.primary)
                .padding(.horizontal, 10).padding(.vertical, 3)
                .background(Scheme.primaryContainer, in: Capsule())
        }
    }
}

/// A quieter square tag, for a book's level and language.
private struct FactTag: View {
    let text: String

    var body: some View {
        Text(text).textStyle(Typo.labelMedium).foregroundStyle(Scheme.onSurfaceVariant)
            .padding(.horizontal, 10).padding(.vertical, 4)
            .background(Scheme.background, in: RoundedRectangle(cornerRadius: Radius.input, style: .continuous))
    }
}

/// A picture across the top of a card, cut to one shape.
private struct CardCover: View {
    let path: String?
    let ratio: CGFloat
    var label: String? = nil

    var body: some View {
        Color.clear.aspectRatio(ratio, contentMode: .fit)
            .overlay { RemoteImage(path: path, contentDescription: label) }
            .clipped()
    }
}

/// "Read more →": the card itself is the link, this says so.
private struct CardLink: View {
    let text: String
    var body: some View { Text(text).textStyle(Typo.labelLarge).foregroundStyle(Scheme.primary).padding(.top, 12) }
}

private struct Muted: View {
    let text: String
    var style: AppTextStyle = Typo.bodySmall
    var lines = 1

    var body: some View {
        if !text.trimmed.isEmpty { Text(text).textStyle(style).foregroundStyle(Scheme.onSurfaceVariant).lineLimit(lines) }
    }
}

private struct CardTitle: View {
    let text: String
    var body: some View { Text(text).textStyle(Typo.titleLarge).foregroundStyle(Scheme.onSurface).lineLimit(2) }
}

/// A blog post in a list: cover, date, title, author and the start of the article.
struct BlogPostRow: View {
    let post: BlogPost
    let onClick: () -> Void

    var body: some View {
        AppCard(padding: 0, onClick: onClick) {
            if let image = post.images.first { CardCover(path: image.imagePath, ratio: coverRatio) }
            VStack(alignment: .leading, spacing: 0) {
                Muted(text: formatDate(post.createdAt)).padding(.bottom, 6)
                CardTitle(text: post.title)
                if let author = post.createdBy?.name { Muted(text: "By \(author)").padding(.top, 2) }
                Muted(text: plainText(post.excerpt ?? post.body), style: Typo.bodyMedium, lines: 3).padding(.top, 8)
                CardLink(text: "Read more →")
            }
            .multilineTextAlignment(.leading)
            .padding(16)
        }
    }
}

/// A fatwa in a list: its category and date, the title, the question and who asked it.
struct FatwaSummaryRow: View {
    let fatwa: Fatwa
    let onClick: () -> Void

    var body: some View {
        AppCard(onClick: onClick) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 8) {
                    TopicPill(fatwa.category)
                    if let answered = fatwa.answeredAt { Muted(text: formatDate(answered)) }
                }
                .padding(.bottom, 8)
                CardTitle(text: fatwa.title)
                Muted(text: plainText(fatwa.question), style: Typo.bodyMedium, lines: 3).padding(.top, 6)
                if let asker = askedBy(fatwa) { Muted(text: asker).padding(.top, 10) }
                CardLink(text: "Read answer →")
            }
            .multilineTextAlignment(.leading)
        }
    }
}

/// "Asked by …", unless the question was sent without a name.
func askedBy(_ fatwa: Fatwa) -> String? {
    guard let asker = fatwa.askerName, !asker.trimmed.isEmpty, asker != anonymousAsker else { return nil }
    return "Asked by \(asker)"
}

struct LibraryCard: View {
    let item: LibraryItem
    let onClick: () -> Void

    var body: some View {
        AppCard(padding: 0, onClick: onClick) {
            if let path = item.imagePath { CardCover(path: path, ratio: wideRatio, label: item.title) }
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    TopicPill(item.topic)
                    Spacer()
                    if item.pdfUrl != nil {
                        Icon.pdf.image.font(.system(size: 17)).foregroundStyle(Brand.gold).accessibilityLabel("PDF available")
                    }
                }
                .padding(.bottom, 10)
                CardTitle(text: item.title)
                if !item.author.trimmed.isEmpty { Muted(text: "by \(item.author)", style: Typo.bodyMedium) }
                let facts = [item.level, item.language].filter { !$0.trimmed.isEmpty }
                if !facts.isEmpty {
                    HStack(spacing: 8) { ForEach(facts, id: \.self) { FactTag(text: $0) } }.padding(.top, 12)
                }
            }
            .multilineTextAlignment(.leading)
            .padding(16)
        }
    }
}

struct AnnouncementCard: View {
    let item: SiteAnnouncement
    let onClick: () -> Void

    var body: some View {
        AppCard(padding: 0, onClick: onClick) {
            if let image = item.images.first { CardCover(path: image.imagePath, ratio: wideRatio) }
            VStack(alignment: .leading, spacing: 0) {
                if let date = item.eventDate { Overline(text: formatDate(date)).padding(.bottom, 6) }
                if let place = item.location, !place.trimmed.isEmpty { Overline(text: place).padding(.bottom, 6) }
                CardTitle(text: item.title)
                Muted(text: plainText(item.body), style: Typo.bodyMedium, lines: 3).padding(.top, 8)
                Muted(text: "Posted \(formatDate(item.createdAt))").padding(.top, 12)
                CardLink(text: "Read more →")
            }
            .multilineTextAlignment(.leading)
            .padding(16)
        }
    }
}

struct TeacherCard: View {
    let teacher: Teacher
    let onClick: () -> Void

    var body: some View {
        AppCard(onClick: onClick) {
            HStack(alignment: .top, spacing: 16) {
                Avatar(name: teacher.name, image: teacher.imageUrl, size: 76, ring: true)
                VStack(alignment: .leading, spacing: 0) {
                    CardTitle(text: teacher.name)
                    Text(teacher.specialization).textStyle(Typo.titleSmall).foregroundStyle(Brand.gold)
                    Muted(text: teacher.bio, style: Typo.bodyMedium, lines: 3).padding(.top, 6)
                    Overline(text: "View profile →").padding(.top, 10)
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}
