import Foundation
import Security

enum KeychainHelper {

    private static let service = "com.nichelia.CopilotWidget"

    // MARK: - Save / Read / Delete

    @discardableResult
    static func save(key: String, value: String) -> Bool {
        guard let data = value.data(using: .utf8) else { return false }

        let query = baseQuery(for: key)
        let attributes: [String: Any] = [kSecValueData as String: data]
        let updateStatus = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)

        if updateStatus == errSecSuccess {
            return true
        }

        if updateStatus == errSecItemNotFound {
            var addQuery = query
            addQuery[kSecValueData as String] = data
            let addStatus = SecItemAdd(addQuery as CFDictionary, nil)
            return addStatus == errSecSuccess
        }

        return false
    }

    static func read(key: String) -> String? {
        var query = baseQuery(for: key)
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        guard status == errSecSuccess, let data = result as? Data else {
            return nil
        }
        return String(data: data, encoding: .utf8)
    }

    @discardableResult
    static func delete(key: String) -> Bool {
        let query = baseQuery(for: key)
        let status = SecItemDelete(query as CFDictionary)
        return status == errSecSuccess || status == errSecItemNotFound
    }

    // MARK: - Keys

    enum Key {
        static let githubToken = "github_pat"
        static let githubUsername = "github_username"
    }

    // MARK: - Convenience

    static var githubToken: String? {
        get { read(key: Key.githubToken) }
        set {
            if let value = newValue {
                save(key: Key.githubToken, value: value)
            } else {
                delete(key: Key.githubToken)
            }
        }
    }

    static var githubUsername: String? {
        get { read(key: Key.githubUsername) }
        set {
            if let value = newValue {
                save(key: Key.githubUsername, value: value)
            } else {
                delete(key: Key.githubUsername)
            }
        }
    }

    // MARK: - Private

    private static func baseQuery(for key: String) -> [String: Any] {
        return [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
        ]
    }
}
