import Observation
import SwiftUI

let couponCodeMax = 32

/// "Both fees" also makes a second code ending in "-C", which has to fit too.
private let bothCodeMax = 30
private let specialPrefix = "SPC-"

/// Letters and digits that are not mistaken for each other (the website's utils/coupon-code.ts).
let couponCodeAlphabet = Array("ABCDEFGHJKLMNPQRSTUVWXYZ23456789")

func suggestCouponCode(prefix: String = "") -> String {
    prefix + String((0..<6).map { _ in couponCodeAlphabet.randomElement()! })
}

/// What the new coupon covers, in the website's words.
func specialCouponCovers(_ applyTo: String) -> String {
    switch applyTo {
    case "BOTH": "Creates two codes: one for the enrollment fee, and the same code ending in -C for one course-fee payment."
    case "COURSE": "Covers one course-fee payment."
    default: "Covers the enrollment fee."
    }
}

/// A coupon's code, with "Generate" for a random one.
struct CouponCodeField: View {
    @Binding var code: String
    let maxLength: Int
    var prefix = ""

    var body: some View {
        HStack(spacing: 4) {
            FormTextField(
                "Coupon code", text: Binding(get: { code }, set: { code = $0.uppercased() }), capitalization: .characters, maxLength: maxLength
            )
            TextButton("Generate") { code = suggestCouponCode(prefix: prefix) }
        }
    }
}

@MainActor
@Observable
final class SpecialCouponModel {
    let courses: Loader<[IdTitle]>
    let runner: ActionRunner
    let student: MoneyStudentFilterModel
    var courseId = ""
    var applyTo = "BOTH"
    var studentFilter: String?
    var validFrom = academyTodayIso()
    var validUntil = moneyAcademyDayIso(plusDays: 30)
    var percentage = ""
    var code = suggestCouponCode(prefix: specialPrefix)

    var codeMax: Int { applyTo == "BOTH" ? bothCodeMax : couponCodeMax }
    private var userId: String { moneyDecodeFilters(studentFilter)["studentId"] ?? "" }

    init(app: AppContainer) {
        courses = Loader(app: app) { try await $0.service(MoneyAPI.self).coupons(type: "DEFAULT", page: 1).courses }
        runner = ActionRunner(app: app)
        student = MoneyStudentFilterModel(app: app)
    }

    var complete: Bool {
        ![courseId, userId, validFrom, validUntil, code].contains { $0.trimmed.isEmpty }
            && code.count <= codeMax && (1...100).contains(Int(percentage) ?? 0)
    }

    var form: FormBody {
        formOf { f in
            f.text("courseId", courseId); f.text("applyTo", applyTo); f.text("userId", userId)
            f.text("validFrom", validFrom); f.text("validUntil", validUntil)
            f.text("percentage", percentage); f.text("code", code.trimmed)
        }
    }

    func create(onCreated: @escaping @MainActor () -> Void) {
        let form = self.form
        runner.run({ try await $0.service(MoneyAPI.self).createSpecialCoupon(form) }, success: "Special coupon created.") { _ in onCreated() }
    }
}

/// The website's "Create Special Coupon": a discount issued straight to one student, without a waiver request.
struct SpecialCouponScreen: View {
    var body: some View {
        WithModel({ SpecialCouponModel(app: $0) }) { SpecialCouponContent(model: $0) }
    }
}

private struct SpecialCouponContent: View {
    @Bindable var model: SpecialCouponModel
    @Environment(Navigator.self) private var nav

    var body: some View {
        let loadError: String? = if case .failed(let message) = model.courses.state { message } else { nil }
        FormScreen(
            "Create special coupon", saving: model.runner.busy, saveLabel: "Create coupon", canSave: model.complete,
            loadError: loadError, onRetry: { model.courses.load() }, onSave: { model.create { nav.pop() } }
        ) {
            Text("For one student only. They get an email and a notification with the code.")
                .textStyle(Typo.bodySmall).foregroundStyle(Scheme.onSurfaceVariant)
            FormDropdown(
                "Course", options: (model.courses.state.value ?? []).map { (value: $0.id, label: $0.title) }, value: model.courseId,
                placeholder: "Choose a course"
            ) { model.courseId = $0 }
            FormDropdown("Fee type", options: moneyApplyToOptions, value: model.applyTo, supporting: specialCouponCovers(model.applyTo)) {
                model.applyTo = $0
            }
            MoneyStudentFilter(model: model.student, filter: model.studentFilter) { model.studentFilter = $0 }
            HStack(alignment: .top, spacing: 8) {
                FormDateField("Valid from", value: model.validFrom) { model.validFrom = $0 }.frame(maxWidth: .infinity)
                FormDateField("Valid until", value: model.validUntil) { model.validUntil = $0 }.frame(maxWidth: .infinity)
            }
            FormNumberField("Discount percentage (%)", text: Binding(get: { model.percentage }, set: { model.percentage = String($0.prefix(3)) }))
            CouponCodeField(code: $model.code, maxLength: model.codeMax, prefix: specialPrefix)
            if model.applyTo == "BOTH", !model.code.trimmed.isEmpty {
                Text("Course-fee code: \(model.code)-C").textStyle(Typo.bodySmall).foregroundStyle(Scheme.onSurfaceVariant)
            }
        }
    }
}
