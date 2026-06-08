//
//  ProfileView.swift
//  BulbApp
//
//  Created by Николай Жирнов on 07.04.2026.
//

import SwiftUI

struct ProfileView: View {
    @Environment(\.appEnvironment) private var env
    @StateObject private var viewModel: ProfileViewModel
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var session: SessionStore
    @State private var isMyPacksPresented = false

    init(profileService: ProfileService) {
        _viewModel = StateObject(wrappedValue: ProfileViewModel(profileService: profileService))
    }

    var headerView: some View {
        ZStack {
            Text("Profile")
                .font(Font.custom("SF Pro", size: 20).weight(.semibold))
                .foregroundColor(.black)

            HStack {
                Spacer()
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.black.opacity(0.7))
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 20)
    }

    var avatarSection: some View {
        VStack(spacing: 18) {
            ProfileAvatarView(
                text: viewModel.profile?.avatarInitial ?? "?",
                backgroundColor: Color(hex: viewModel.profile?.avatarColorHex ?? "CAA2FF")
            )

            Text(viewModel.profile?.displayUsername ?? "")
                .font(Font.custom("SF Pro", size: 20).weight(.medium))
                .foregroundColor(.black)
        }
        .padding(.top, 50)
    }

    var accountSection: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Account")
                .font(Font.custom("SF Pro", size: 18).weight(.semibold))
                .foregroundColor(.black)

            ProfileAccountCard(
                email: viewModel.profile?.email ?? "",
                onLogout: {
                    Task {
                        await viewModel.logout()
                        dismiss()
                    }
                }
            )
        }
        .padding(.horizontal, 32)
        .padding(.top, 30)
    }

    var contentSection: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Content")
                .font(Font.custom("SF Pro", size: 18).weight(.semibold))
                .foregroundColor(.black)

            HStack(spacing: 16) {
                ProfileContentCard(
                    title: "Favorites",
                    imageName: "heart",
                    imageSize: .init(width: 155, height: 155),
                    imageOffset: .init(width: 5, height: 35),
                    imageRotation: 13.56,
                    action: { /* TODO: open favorites */ }
                )

                ProfileContentCard(
                    title: "My packs",
                    imageName: "cards",
                    imageSize: .init(width: 160, height: 160),
                    imageOffset: .init(width: 15, height: 30),
                    showsComingSoon: false,
                    action: { isMyPacksPresented = true }
                )
            }
        }
        .padding(.horizontal, 32)
        .padding(.top, 30)
    }

    var body: some View {
        ZStack {
            Color(hex: "B3B3B3").ignoresSafeArea()

            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 0) {
                        headerView
                        avatarSection
                        accountSection
                        contentSection
                        Spacer(minLength: 40)
                    }
                }
            }
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 36))
            .padding(.top, 59)
            .ignoresSafeArea(edges: .bottom)
        }
        .task {
            await viewModel.load()
        }
        .fullScreenCover(isPresented: $isMyPacksPresented) {
            MyGamesView(gameService: env.gameService)
        }
    }
}

#Preview {
    ProfileView(profileService: MockProfileService())
        .environmentObject(SessionStore())
}
