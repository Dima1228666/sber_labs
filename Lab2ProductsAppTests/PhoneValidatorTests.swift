import Testing
@testable import Lab2ProductsApp

struct PhoneValidatorTests {

    @Test(arguments: [
        "+79161234567",
        "89161234567",
        "+7 (916) 123-45-67",
        "8 (495) 123-45-67",
        "+7 383 123 45 67",
        "8-800-123-45-67"
    ])
    func validRussianNumbers(_ phone: String) {
        #expect(PhoneValidator.isValid(phone))
    }

    @Test(arguments: [
        "",
        "+7",
        "+7916123456",
        "+791612345678",
        "+12345678901",
        "79161234567",
        "+7 701 123-45-67",
        "+7 601 123-45-67",
        "+7916ABC4567",
        "++79161234567",
        "8916123456!"
    ])
    func invalidNumbers(_ phone: String) {
        #expect(!PhoneValidator.isValid(phone))
    }
}
