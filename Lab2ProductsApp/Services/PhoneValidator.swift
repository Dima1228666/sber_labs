import Foundation

enum PhoneValidator {
    static func isValid(_ phone: String) -> Bool {
        let normalized = phone.filter { !" ()-".contains($0) }
        let pattern = #"^(?:\+7|8)[3489][0-9]{9}$"#
        return normalized.range(of: pattern, options: .regularExpression)
            == normalized.startIndex..<normalized.endIndex
    }
}
