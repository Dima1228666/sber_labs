import Foundation

final class StorageService {

    static let shared = StorageService()

    private let defaults = UserDefaults.standard
    private let fileManager = FileManager.default

    private enum Keys {
        static let login = "user_login"
        static let password = "user_password"
        static let sortAscending = "sort_ascending"
        static let profile = "user_profile"
    }

    private var avatarURL: URL {
        let documents = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return documents.appendingPathComponent("user_avatar.jpg")
    }

    private init() {}

    // MARK: - Auth

    var hasCredentials: Bool {
        savedLogin != nil && savedPassword != nil
    }

    var savedLogin: String? {
        defaults.string(forKey: Keys.login)
    }

    var savedPassword: String? {
        defaults.string(forKey: Keys.password)
    }

    func saveCredentials(login: String, password: String) {
        defaults.set(login, forKey: Keys.login)
        defaults.set(password, forKey: Keys.password)
    }

    func checkCredentials(login: String, password: String) -> Bool {
        return savedLogin == login && savedPassword == password
    }

    // MARK: - Sort

    var isSortAscending: Bool {
        get {
            if defaults.object(forKey: Keys.sortAscending) == nil {
                return true
            }
            return defaults.bool(forKey: Keys.sortAscending)
        }
        set {
            defaults.set(newValue, forKey: Keys.sortAscending)
        }
    }

    // MARK: - Profile & Avatar

    func loadProfile() -> Profile {
        if let data = defaults.data(forKey: Keys.profile),
           let decoded = try? JSONDecoder().decode(Profile.self, from: data) {
            return decoded
        }
        let initial = Profile()
        saveProfile(initial)
        return initial
    }

    func saveProfile(_ profile: Profile) {
        if let data = try? JSONEncoder().encode(profile) {
            defaults.set(data, forKey: Keys.profile)
        }
    }

    func loadAvatarData() -> Data? {
        return try? Data(contentsOf: avatarURL)
    }

    func saveAvatarData(_ data: Data) {
        try? data.write(to: avatarURL, options: .atomic)
    }

    func removeAvatarData() {
        try? fileManager.removeItem(at: avatarURL)
    }

    // MARK: - Full Reset

    func clearAll() {
        defaults.removeObject(forKey: Keys.login)
        defaults.removeObject(forKey: Keys.password)
        defaults.removeObject(forKey: Keys.sortAscending)
        defaults.removeObject(forKey: Keys.profile)
        removeAvatarData()
    }
}
