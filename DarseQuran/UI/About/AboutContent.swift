import Foundation

// The words of the website's About page (app/about/page.tsx); keep the two in step.

let aboutOurStory = "Darse-Quran is a non-profit Sunni Islamic media and educational organization based in Jammu & Kashmir, South Asia. Established with the objective of spreading the authentic teachings of Islam, Darse-Quran strives to convey the message of the Holy Qur'an and Sunnah to people across the globe through education, media, publications, and community engagement."

let aboutAtAGlance = [
    Fact(label: "Founded", value: "2022"),
    Fact(label: "Students enrolled", value: "450+"),
    Fact(label: "Based in", value: "Tangmarg, Kashmir"),
    Fact(label: "Classes", value: "Live on Google Meet"),
    Fact(label: "Languages", value: teachingLanguages),
    Fact(label: "Class size", value: "Small groups or one-to-one"),
    Fact(label: "Female teachers", value: "Available"),
    Fact(label: "Certificate", value: "On completion"),
    Fact(label: "UDYAM registration", value: "UDYAM-JK-03-0056071"),
]

let aboutVision = "To become a trusted global platform for authentic Islamic knowledge, nurturing individuals and communities through education, media, and guidance rooted in the Qur'an and Sunnah according to the understanding of Ahlus Sunnah wal Jama'ah."

let aboutMission = "We are engaged in propagating the religion of Islam, elucidating its principles and tenets, addressing misconceptions, and providing well-researched responses to doubts and false allegations directed against the religion. Through various educational and media initiatives, we seek to inspire faith, understanding, peace, and positive character in society."

let aboutObjectives = [
    "To spread authentic Islamic teachings worldwide.",
    "To educate and empower Muslims through knowledge.",
    "To address misconceptions about Islam with wisdom and evidence.",
    "To promote peace, morality, and spiritual development.",
    "To provide accessible Islamic education through modern technology and traditional scholarship.",
]

struct Initiative {
    let title: String
    let intro: String
    let points: [String]
    var note: String? = nil
}

let aboutInitiatives = [
    Initiative(
        title: "Digital Media",
        intro: "Through platforms such as Facebook, Instagram, X (Twitter), and YouTube, we regularly publish:",
        points: [
            "Islamic lectures and reminders",
            "Educational articles and videos",
            "Qur'anic reflections and teachings",
            "Question & Answer sessions",
            "Awareness campaigns on contemporary issues",
        ],
        note: "Today, Darse-Quran reaches thousands of followers across various social media platforms."
    ),
    Initiative(
        title: "Print Publications",
        intro: "We contribute to Islamic literature through articles, columns, and books published in local and international media. Notable publications include:",
        points: [
            "Islam: Questions, Myths & Reality (Urdu & English)",
            "Radd-e-Gohar Shahiyat",
            "Qadyaniyat",
            "Who Is Mehdi?",
            "Various booklets and research publications",
        ]
    ),
    Initiative(
        title: "Educational Academy",
        intro: "Darse-Quran Academy is our dedicated institution for providing quality Islamic learning online and offline. Courses include:",
        points: [
            "Qur'an Reading & Tajweed",
            "Hifz-ul-Qur'an",
            "Seerah Studies & Islamic Beliefs",
            "Youth Development Programs",
            "Specialized Islamic Courses",
        ],
        note: "Alhamdulillah, over 450 students have enrolled in various courses."
    ),
    Initiative(
        title: "Community Programs",
        intro: "We regularly organize events to engage and educate the community, often in collaboration with scholars from prestigious institutions like Darul Uloom Deoband:",
        points: [
            "Islamic conferences and seminars",
            "Educational workshops",
            "Live discussion programs",
            "Question & Answer sessions",
            "Community awareness campaigns",
        ]
    ),
]

let aboutValues = [
    Fact(label: "Authenticity", value: "Teaching rooted in classical Sunni scholarship, with clarity and care for the sources of Islam."),
    Fact(label: "Accessibility", value: "Online classes and resources so students worldwide can learn, with a schedule that respects daily life."),
    Fact(label: "Excellence", value: "Structured programs, qualified teachers, and regular assessment for steady progress."),
]
