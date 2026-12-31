import XCTest
@testable import DarseQuran

final class WhatsAppUrlTests: XCTestCase {
    func testTheChatCarriesTheUsualFirstMessage() {
        let contact = ContactInfo(whatsapp: "+91 96229-66911", whatsappDefaultMessage: "Assalamu alaikum & welcome")
        XCTAssertEqual("https://wa.me/919622966911?text=Assalamu%20alaikum%20%26%20welcome", whatsAppUrl(contact)?.absoluteString)
        XCTAssertEqual("https://wa.me/919622966911", whatsAppUrl(ContactInfo(whatsapp: "919622966911"))?.absoluteString)
    }

    func testNoNumberMeansNoButton() {
        XCTAssertNil(whatsAppUrl(nil))
        XCTAssertNil(whatsAppUrl(ContactInfo(whatsapp: " ")))
    }
}
