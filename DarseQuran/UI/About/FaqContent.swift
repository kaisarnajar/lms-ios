import Foundation

struct Faq: Equatable {
    let question: String
    let answer: String
}

struct FaqGroup {
    let heading: String
    let items: [Faq]
}

/// The website's general questions (content/faq/questions.ts); keep the two in step.
let faqGroups = [
    FaqGroup(heading: "About the academy", items: [
        Faq(
            question: "What is Darse Quran Academy?",
            answer: "Darse Quran Academy is an online Quran and Islamic studies academy founded in 2022 and based in Tangmarg, Kashmir. It teaches Quran reading, Tajweed, Hifz, Arabic and Islamic studies in live online classes."
        ),
        Faq(
            question: "Where is the academy located?",
            answer: "Treran, Tangmarg, Baramulla, Jammu and Kashmir 193402, India. All classes are held online."
        ),
        Faq(
            question: "Who are the teachers?",
            answer: "Qualified teachers of Quran, Tajweed, Hifz and Islamic studies. Each teacher has a profile on the Teachers page listing their subjects and courses."
        ),
        Faq(
            question: "Do you have female teachers?",
            answer: "Yes. Sisters and girls can study with a female teacher."
        ),
    ]),
    FaqGroup(heading: "Classes", items: [
        Faq(
            question: "How are classes held?",
            answer: "Live on Google Meet. The teacher sees and hears each student and corrects recitation in real time."
        ),
        Faq(
            question: "Are classes one-to-one or in groups?",
            answer: "Both. Groups are kept small, and one-to-one classes are available."
        ),
        Faq(
            question: "Which languages are classes taught in?",
            answer: "English, Urdu and Kashmiri."
        ),
        Faq(
            question: "Are classes for kids or adults?",
            answer: "Both. There are courses for children from about four years old, for teenagers and for adults, including complete beginners."
        ),
        Faq(
            question: "What do I need to join a class?",
            answer: "A phone, tablet or computer with a stable internet connection and the Google Meet app or a browser."
        ),
        Faq(
            question: "What if I miss a class?",
            answer: "Tell your teacher in advance where possible; the teacher will tell you what to revise before the next class."
        ),
    ]),
    FaqGroup(heading: "Courses", items: [
        Faq(
            question: "Which courses do you offer?",
            answer: "Noorani Qaida and Quran reading, Tajweed, Hifz (memorization), Quranic Arabic and Islamic studies (Elm e Deen). The Courses page lists every course open now with its fees and start date."
        ),
        Faq(
            question: "I cannot read Arabic at all. Where do I start?",
            answer: "Start with the Noorani Qaida, which teaches the Arabic letters and reading step by step."
        ),
        Faq(
            question: "How long does a course take?",
            answer: "Each course page shows its duration; most run for six months to a year."
        ),
        Faq(
            question: "Do I get a certificate?",
            answer: "Yes. Students receive a certificate when they complete a course."
        ),
    ]),
    FaqGroup(heading: "Fees and enrollment", items: [
        Faq(
            question: "How much do classes cost?",
            answer: "Each course has an enrollment fee and a monthly fee in Indian rupees (INR), shown on its course page."
        ),
        Faq(
            question: "How do I pay?",
            answer: "All common payment methods are accepted. After enrolling you pay from your profile."
        ),
        Faq(
            question: "Are fees refundable?",
            answer: "No. Fees are non-refundable."
        ),
        Faq(
            question: "How do I enroll?",
            answer: "Create an account, complete your profile, open the course and press the enrollment button. Pay the enrollment fee and the academy confirms your place."
        ),
        Faq(
            question: "Can I try a class before paying?",
            answer: "Message us on WhatsApp and we will tell you what is possible for the course you are interested in."
        ),
        Faq(
            question: "How do I contact the academy?",
            answer: "On WhatsApp, by phone or by email. Press Contact us below for the details."
        ),
    ]),
]
