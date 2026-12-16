import Foundation

struct Profile: Codable, Equatable {
    static let nameLimit = 20
    static let emojis = ["🐱", "🐶", "🦊", "🐼", "🐻", "🐸", "🐨", "🐯"]

    var firstName: String = ""
    var lastName: String = ""
    var phoneNumber: String = ""
    var notes: String = ""
    var avatarEmoji: String = Profile.emojis.randomElement() ?? "🙂"
}
