import SwiftUI

private let maxStars = 5
private let homeReviews = 4

/// Longer reviews are cut here, with "Read more", so the cards in the row share one height (the website's clamp).
private let quoteLines = 5

/// The website's StudentTestimonials: approved reviews, or an invitation to write the first.
struct TestimonialsSection: View {
    let reviews: [Review]
    let onWriteReview: () -> Void

    var body: some View {
        SectionHeader(
            title: "What our students say", kicker: "Student stories",
            description: "Hear from learners across Jammu & Kashmir and beyond who study with us online.",
            action: "Write", onAction: onWriteReview
        )
        .padding(.top, 32)
        if reviews.isEmpty {
            Text("Be the first to share your experience — your review may appear here after admin approval.")
                .textStyle(Typo.bodySmall).foregroundStyle(Scheme.onSurfaceVariant)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 20).padding(.vertical, 16)
        } else {
            Strip(Array(reviews.prefix(homeReviews))) { TestimonialCard(review: $0) }
        }
    }
}

struct TestimonialCard: View {
    let review: Review
    @State private var reading = false
    @State private var cut = false

    var body: some View {
        AppCard {
            Stars(rating: review.rating).padding(.bottom, 10)
            Text("“\(review.quote)”")
                .textStyle(Typo.bodyMedium).foregroundStyle(Scheme.onSurface)
                .lineLimit(quoteLines, reservesSpace: true)
                .background { overflowProbe }
            // The row keeps its height whether or not there is more to read, so the cards line up.
            HStack { if cut { TextButton("Read more") { reading = true }.padding(.leading, -12) } }.frame(height: 40)
            HairlineDivider().padding(.bottom, 12)
            Reviewer(review: review)
        }
        .frame(width: 290)
        .materialDialog(isPresented: $reading) {
            Reviewer(review: review).padding(.bottom, 16)
            ViewThatFits(in: .vertical) {
                fullReview
                ScrollView { fullReview }
            }
            HStack { Spacer(); BarTextButton("Close") { reading = false } }.padding(.top, 16)
        }
    }

    /// Falls through to the second view when the whole quote is taller than its five lines.
    private var overflowProbe: some View {
        ViewThatFits(in: .vertical) {
            Text("“\(review.quote)”").textStyle(Typo.bodyMedium).hidden().onAppear { cut = false }
            Color.clear.onAppear { cut = true }
        }
        .accessibilityHidden(true)
    }

    private var fullReview: some View {
        VStack(alignment: .leading, spacing: 12) {
            Stars(rating: review.rating)
            Text("“\(review.quote)”").textStyle(Typo.bodyLarge).foregroundStyle(Scheme.onSurface)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct Stars: View {
    let rating: Int

    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<maxStars, id: \.self) { i in
                (i < rating ? Icon.star : Icon.starOutline).image
                    .font(.system(size: 15))
                    .foregroundStyle(i < rating ? Brand.gold : Scheme.outline)
                    .frame(width: 18, height: 18)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(rating) out of \(maxStars) stars")
    }
}

private struct Reviewer: View {
    let review: Review

    var body: some View {
        HStack(spacing: 12) {
            Avatar(name: review.name, image: nil)
            VStack(alignment: .leading, spacing: 0) {
                if let name = review.name { Text(name).textStyle(Typo.titleSmall).foregroundStyle(Scheme.onSurface) }
                if let location = review.location { Text(location).textStyle(Typo.bodySmall).foregroundStyle(Scheme.onSurfaceVariant) }
                if let course = review.course { Text(course).textStyle(Typo.labelMedium).foregroundStyle(Brand.gold) }
            }
            .lineLimit(1)
        }
    }
}
