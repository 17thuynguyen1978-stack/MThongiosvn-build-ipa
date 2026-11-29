import Foundation

enum AuthValidationResult {
    case success(AccessKeyRecord)
    case emptyInput
    case invalidKey
    case lockedKey
    case revokedKey
    case expiredKey

    var errorMessage: String? {
        switch self {
        case .success:
            return nil
        case .emptyInput:
            return "Vui lòng nhập mã Key để tiếp tục."
        case .invalidKey:
            return "Mã Key không chính xác hoặc không tồn tại trong hệ thống."
        case .lockedKey:
            return "Mã Key này hiện đang bị Quản trị viên tạm khóa."
        case .revokedKey:
            return "Mã Key này đã bị thu hồi vĩnh viễn."
        case .expiredKey:
            return "Mã Key này đã hết hạn sử dụng."
        }
    }
}

final class KeyAuthService {
    static let shared = KeyAuthService()

    private let vaultAccount = "mthongiosvn_key_registry_v1"
    private let activeSessionAccount = "mthongiosvn_active_session_hash_v1"

    private let defaultUserKeyHash = "e2f8a3c9b1d4e6f7a8b9c0d1e2f3a4b5c6d7e8f9a0b1c2d3e4f5a6b7c8d9e0f1"
    private let defaultAdminKeyHash = "9a8b7c6d5e4f3a2b1c0d9e8f7a6b5c4d3e2f1a0b9c8d7e6f5a4b3c2d1e0f9a8b"

    private init() {
        bootstrapDefaultKeysIfNeeded()
    }

    private func bootstrapDefaultKeysIfNeeded() {
        var records = loadAllKeys()
        var didChange = false

        if !records.contains(where: { $0.keyHash == defaultUserKeyHash }) {
            let defaultRecord = AccessKeyRecord(
                id: UUID(),
                label: "Key Mặc Định Hệ Thống",
                maskedHint: "Mtho••••••••Ipa",
                keyHash: defaultUserKeyHash,
                role: .vip,
                status: .active,
                createdAt: Date(),
                expiresAt: nil,
                lastUsedAt: nil,
                isBuiltInDefault: true
            )
            records.insert(defaultRecord, at: 0)
            didChange = true
        }

        if !records.contains(where: { $0.keyHash == defaultAdminKeyHash }) {
            let adminRecord = AccessKeyRecord(
                id: UUID(),
                label: "Master Admin Key",
                maskedHint: "Mtho••••••••2026",
                keyHash: defaultAdminKeyHash,
                role: .admin,
                status: .active,
                createdAt: Date(),
                expiresAt: nil,
                lastUsedAt: nil,
                isBuiltInDefault: true
            )
            records.append(adminRecord)
            didChange = true
        }

        if didChange {
            saveAllKeys(records)
        }
    }

    func loadAllKeys() -> [AccessKeyRecord] {
        guard let data = KeychainStorage.shared.load(account: vaultAccount) else {
            return []
        }
        do {
            return try JSONDecoder().decode([AccessKeyRecord].self, from: data)
        } catch {
            return []
        }
    }

    private func saveAllKeys(_ records: [AccessKeyRecord]) {
        guard let data = try? JSONEncoder().encode(records) else { return }
        KeychainStorage.shared.save(data: data, forAccount: vaultAccount)
    }

    func verifyAndLogin(rawKey: String) -> AuthValidationResult {
        let trimmed = rawKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return .emptyInput
        }

        let inputHash = CryptoHasher.sha256Hash(of: trimmed)
        var records = loadAllKeys()

        guard let index = records.firstIndex(where: { $0.keyHash == inputHash }) else {
            return .invalidKey
        }

        let record = records[index]
        switch record.status {
        case .locked:
            return .lockedKey
        case .revoked:
            return .revokedKey
        case .active:
            if record.isExpired {
                return .expiredKey
            }
        }

        records[index].lastUsedAt = Date()
        saveAllKeys(records)

        if let sessionData = inputHash.data(using: .utf8) {
            KeychainStorage.shared.save(data: sessionData, forAccount: activeSessionAccount)
        }

        return .success(records[index])
    }

    func restoreSavedSession() -> AccessKeyRecord? {
        guard let data = KeychainStorage.shared.load(account: activeSessionAccount),
              let savedHash = String(data: data, encoding: .utf8) else {
            return nil
        }

        let records = loadAllKeys()
        guard let matched = records.first(where: { $0.keyHash == savedHash }),
              matched.canAuthenticate else {
            clearSavedSession()
            return nil
        }

        return matched
    }

    func clearSavedSession() {
        KeychainStorage.shared.delete(account: activeSessionAccount)
    }

    @discardableResult
    func createNewKey(label: String, customRawKey: String?, role: KeyRole, validDays: Int?) -> (record: AccessKeyRecord, plainKeyOnce: String) {
        let rawKey: String
        if let custom = customRawKey?.trimmingCharacters(in: .whitespacesAndNewlines), !custom.isEmpty {
            rawKey = custom
        } else {
            rawKey = CryptoHasher.generateSecureKey()
        }

        let hash = CryptoHasher.sha256Hash(of: rawKey)
        let prefix = String(rawKey.prefix(4))
        let suffix = String(rawKey.suffix(4))
        let masked = rawKey.count > 8 ? "\(prefix)••••••••\(suffix)" : "••••••••"

        let expiryDate: Date?
        if let days = validDays, days > 0 {
            expiryDate = Calendar.current.date(byAdding: .day, value: days, to: Date())
        } else {
            expiryDate = nil
        }

        let newRecord = AccessKeyRecord(
            id: UUID(),
            label: label.isEmpty ? "Key Người Dùng" : label,
            maskedHint: masked,
            keyHash: hash,
            role: role,
            status: .active,
            createdAt: Date(),
            expiresAt: expiryDate,
            lastUsedAt: nil,
            isBuiltInDefault: false
        )

        var records = loadAllKeys()
        records.removeAll { $0.keyHash == hash }
        records.insert(newRecord, at: 0)
        saveAllKeys(records)

        return (newRecord, rawKey)
    }

    func updateKeyStatus(id: UUID, newStatus: KeyStatus) {
        var records = loadAllKeys()
        guard let index = records.firstIndex(where: { $0.id == id }) else { return }
        records[index].status = newStatus
        saveAllKeys(records)
    }

    func deleteRevokedKey(id: UUID) {
        var records = loadAllKeys()
        records.removeAll { $0.id == id && !$0.isBuiltInDefault }
        saveAllKeys(records)
    }
}
