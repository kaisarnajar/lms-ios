import SwiftUI

/// Someone on the About page; [image] is the website's path of their picture, without one their [initials] show.
struct AboutPerson: Equatable {
    let name: String
    var role: String? = nil
    var image: String? = nil
    var initials: String? = nil
}

struct AboutLeader {
    let name: String
    let badge: String
    let line: String
    let image: String
    var linkedIn: String? = nil
    var email: String? = nil
}

let aboutLeaders = [
    AboutLeader(
        name: "Talib Ul Islam", badge: "Founder & Executive Director",
        line: "Pursuing B.Sc. (Hons.) Geology at Cluster University Srinagar", image: "/team/talib-ul-islam.jpg"
    ),
    AboutLeader(
        name: "Kaisar Ahmad Najar", badge: "Chief Technology Officer",
        line: "Senior Software Engineer @ Lenskart", image: "/team/kaisar-ahmad-najar.jpg",
        linkedIn: "https://www.linkedin.com/in/kaisarnajar/", email: "kaisarnajar11114@gmail.com"
    ),
]

let aboutSupervisors = [
    AboutPerson(
        name: "Mufti Muzaffar Hussain Qasmi", role: "Shaykh-ul-Hadith, Darul Uloom Sopore",
        image: "/scholars/mufti-muzaffar-hussain-qasmi.jpg"
    ),
    AboutPerson(
        name: "Mufti Sultan Ahmad Qasmi", role: "Shaykh-ul-Hadith & Head Mufti, Siraj-ul-Uloom Srinagar",
        image: "/scholars/mufti-sultan-ahmad-qasmi.jpg"
    ),
    AboutPerson(
        name: "Qazi Muhammad Imran", role: "Shaykh-ul-Hadith, Darul Uloom Bilalya", image: "/scholars/qazi-muhammad-imran.png"
    ),
    AboutPerson(
        name: "Mufti Abdur Rashid Qasmi", role: "Mohtamim Darul Uloom Shutloo Rafiabad",
        image: "/scholars/mufti-abdur-rashid-qasmi.png"
    ),
]

let aboutCommittee = [
    AboutPerson(name: "Rayees Ah Magray", image: "/team/rayees-ah-magray.jpg", initials: "RM"),
    AboutPerson(name: "Huzaif-ul-Riyaz", initials: "HR"),
    AboutPerson(name: "Moazim Riyaz", initials: "MR"),
    AboutPerson(name: "Hafiz Abdul Basit", initials: "AB"),
    AboutPerson(name: "Mufti Shakeel Ah Qasmi", image: "/team/mufti-shakeel-ah-qasmi.jpg", initials: "SQ"),
    AboutPerson(name: "Mufti Adil Ahmad Jamie", initials: "AJ"),
    AboutPerson(name: "Mufti Asif Ah Qasmi", initials: "AQ"),
]

/// "Our Foundation": the founder and the CTO, the supervising scholars and the executive committee.
struct AboutFoundation: View {
    var body: some View {
        ForEach(aboutLeaders, id: \.name) { LeaderCard(leader: $0) }
        PeopleCard(
            title: "Guidance & Supervision",
            intro: "Our scholarly guidance shapes the vision and direction of the organization:", people: aboutSupervisors
        )
        PeopleCard(
            title: "Executive Committee",
            intro: "The growth of Darse-Quran is supported by dedicated individuals and volunteers:",
            people: aboutCommittee, footer: "And many other well-wishers."
        )
    }
}

private struct LeaderCard: View {
    let leader: AboutLeader
    @Environment(AppContainer.self) private var app

    var body: some View {
        AppCard(padding: 24) {
            VStack(spacing: 0) {
                Avatar(name: leader.name, image: leader.image, size: 96, ring: true)
                Overline(text: leader.badge)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 12).padding(.vertical, 5)
                    .background(Scheme.primaryContainer, in: Capsule())
                    .padding(.top, 16)
                Text(leader.name).textStyle(Typo.headlineSmall).foregroundStyle(Scheme.onSurface).padding(.top, 10)
                Text(leader.line).textStyle(Typo.titleSmall).foregroundStyle(Brand.gold)
                HStack(spacing: 10) {
                    if let link = leader.linkedIn { linkButton("LinkedIn") { openWeb(link) } }
                    if let email = leader.email { linkButton("Email") { openOutside("mailto:\(email)", toast: app.toaster) } }
                }
                .padding(.top, leader.linkedIn == nil ? 0 : 16)
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
        }
    }

    private func linkButton(_ text: String, action: @escaping () -> Void) -> some View {
        PillButton(text: text, foreground: Scheme.primary, outline: Brand.outlineSoft, height: 44, action: action)
    }
}

private struct PeopleCard: View {
    let title: String
    let intro: String
    let people: [AboutPerson]
    var footer: String? = nil

    var body: some View {
        AppCard {
            Text(title).textStyle(Typo.titleLarge).foregroundStyle(Scheme.onSurface)
            Text(intro).textStyle(Typo.bodyMedium).foregroundStyle(Scheme.onSurfaceVariant).padding(.top, 6)
            ForEach(people, id: \.name) { person in
                HStack(spacing: 14) {
                    portrait(person)
                    VStack(alignment: .leading, spacing: 0) {
                        Text(person.name).textStyle(Typo.titleMedium).foregroundStyle(Scheme.onSurface)
                        if let role = person.role { Text(role).textStyle(Typo.bodySmall).foregroundStyle(Brand.gold) }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .accessibilityElement(children: .combine)
                .padding(.top, 14)
            }
            if let footer { Text(footer).textStyle(Typo.bodyMedium).foregroundStyle(Scheme.onSurfaceVariant).padding(.top, 14) }
        }
    }

    @ViewBuilder
    private func portrait(_ person: AboutPerson) -> some View {
        if person.image != nil {
            Avatar(name: person.name, image: person.image, size: 60, ring: true)
        } else {
            Text(person.initials ?? "").textStyle(Typo.titleLarge).foregroundStyle(Brand.gold)
                .frame(width: 60, height: 60)
                .background(Scheme.primaryContainer, in: Circle())
                .padding(4)
                .overlay(Circle().strokeBorder(Brand.gold.opacity(0.4), lineWidth: 2))
                .accessibilityHidden(true)
        }
    }
}
