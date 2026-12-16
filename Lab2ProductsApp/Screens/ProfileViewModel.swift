import Foundation
import UIKit

@MainActor
final class ProfileViewModel: ObservableObject {

    @Published var firstName: String {
        didSet {
            let limited = String(firstName.prefix(Profile.nameLimit))
            if firstName != limited {
                firstName = limited
                return
            }
            saveProfile()
        }
    }

    @Published var lastName: String {
        didSet {
            let limited = String(lastName.prefix(Profile.nameLimit))
            if lastName != limited {
                lastName = limited
                return
            }
            saveProfile()
        }
    }

    @Published var phoneNumber: String {
        didSet {
            saveProfile()
        }
    }

    @Published var notes: String {
        didSet {
            saveProfile()
        }
    }

    @Published private(set) var avatarImage: UIImage?
    let avatarEmoji: String

    private let storage: StorageService

    var isPhoneInvalid: Bool {
        !phoneNumber.isEmpty && !PhoneValidator.isValid(phoneNumber)
    }

    init(storage: StorageService = .shared) {
        self.storage = storage
        let saved = storage.loadProfile()
        self.firstName = saved.firstName
        self.lastName = saved.lastName
        self.phoneNumber = saved.phoneNumber
        self.notes = saved.notes
        self.avatarEmoji = saved.avatarEmoji

        if let data = storage.loadAvatarData() {
            self.avatarImage = UIImage(data: data)
        }
    }

    func updatePhoto(from data: Data) {
        guard let image = UIImage(data: data) else { return }
        avatarImage = image
        if let jpeg = image.jpegData(compressionQuality: 0.8) {
            storage.saveAvatarData(jpeg)
        }
    }

    func removePhoto() {
        avatarImage = nil
        storage.removeAvatarData()
    }

    private func saveProfile() {
        let profile = Profile(
            firstName: firstName,
            lastName: lastName,
            phoneNumber: phoneNumber,
            notes: notes,
            avatarEmoji: avatarEmoji
        )
        storage.saveProfile(profile)
    }
}
