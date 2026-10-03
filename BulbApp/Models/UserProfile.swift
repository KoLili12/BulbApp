//
//  UserProfile.swift
//  BulbApp
//

import Foundation

/// Текущий пользователь — `UserResponse` сервиса `auth` (`GET /auth/me`).
struct UserProfile: Codable, Hashable, Identifiable {
    let id: UUID
    /// Может быть пустым у аккаунтов из соцсетей — у e-mail-регистрации заполнен всегда.
    let username: String?
    let email: String?
    /// Номер аватара на бэкенде (по умолчанию 1). Сохранять его API пока не умеет,
    /// поэтому выбранный аватар живёт локально в `AvatarStore`.
    let avatarIndex: Int
    let isVerified: Bool
    let createdAt: Date?
}
