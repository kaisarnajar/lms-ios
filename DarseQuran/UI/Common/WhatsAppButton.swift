import SwiftUI

private let urlUnreserved = CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~")

/// The WhatsApp chat with the academy, with its usual first message; nil when no number is set.
func whatsAppUrl(_ contact: ContactInfo?) -> URL? {
    let number = (contact?.whatsapp ?? "").filter(isDigitChar)
    guard !number.isEmpty else { return nil }
    let message = (contact?.whatsappDefaultMessage ?? "").addingPercentEncoding(withAllowedCharacters: urlUnreserved) ?? ""
    return URL(string: "https://wa.me/\(number)" + (message.isEmpty ? "" : "?text=\(message)"))
}

/// The website's round WhatsApp help button; nothing until the academy's number is known.
struct WhatsAppButton: View {
    let contact: ContactInfo?

    var body: some View {
        if let url = whatsAppUrl(contact) {
            Button { UIApplication.shared.open(url) } label: {
                Image("WhatsApp").resizable().scaledToFit()
                    .frame(width: 28, height: 28)
                    .foregroundStyle(.white)
                    .frame(width: 56, height: 56)
                    .background(FixedColors.whatsApp, in: Circle())
                    .contentShape(Circle())
            }
            .buttonStyle(PressableStyle(shape: Circle()))
            .shadow(color: .black.opacity(0.25), radius: 5, x: 0, y: 3)
            .accessibilityLabel("Chat with us on WhatsApp")
        }
    }
}
