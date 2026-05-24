//
//  ProfileViewModel.swift
//  BulbApp
//

import SwiftUI
import Combine

@MainActor
final class ProfileViewModel: ObservableObject {
    private let profileService: ProfileService

    @Published var profile: UserProfile?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil

    init(profileService: ProfileService) {
        self.profileService = profileService
    }

    func load() async {
        defer { isLoading = false }
        isLoading = true

        do {
            self.profile = try await profileService.fetchCurrentProfile()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func resetPassword() async {
        do {
            try await profileService.resetPassword()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func logout() async {
        do {
            try await profileService.logout()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
