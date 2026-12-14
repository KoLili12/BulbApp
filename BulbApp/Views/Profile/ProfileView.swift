//
//  ProfileView.swift
//  BulbApp
//
//  Created by Николай Жирнов on 07.04.2026.
//

import SwiftUI

struct ProfileView: View {
    @Environment(\.appEnvironment) private var env
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: ProfileViewModel
    @ObservedObject private var avatarStore = AvatarStore.shared
    @ObservedObject private var themeStore = ThemeStore.shared

    @Environment(\.locale) private var locale
    @State private var isPsychologicalProfilePresented = false
    @State private var isMyCardsPresented = false
    @State private var isAvatarPickerPresented = false
    @State private var isResetPasswordPresented = false

    init(profileService: ProfileService) {
        _viewModel = StateObject(wrappedValue: ProfileViewModel(profileService: profileService))
    }

    /// Размеры из макета (iPhone 15 Pro, 393 × 852).
    private enum Layout {
        static let sheetTop: CGFloat = 51
        static let sheetCornerRadius: CGFloat = 36
        static let horizontalPadding: CGFloat = 22
        static let avatarSize: CGFloat = 82
    }

    var body: some View {
        NavigationStack {
            root
                .toolbar(.hidden, for: .navigationBar)
        }
        .interactiveCover(enabled: !isPsychologicalProfilePresented && !isAvatarPickerPresented)
    }

    private var root: some View {
        ZStack {
            Color(lightHex: "B3B3B3", darkHex: "000000")
                .ignoresSafeArea()

            sheet
                .padding(.top, Layout.sheetTop)
                .ignoresSafeArea(edges: [.top, .bottom])
                .blur(radius: isAvatarPickerPresented ? 7.5 : 0)

            if isAvatarPickerPresented {
                AvatarPickerView(
                    initialAvatar: avatarStore.avatar,
                    onSave: { avatar in
                        avatarStore.save(avatar)
                        withAnimation(.easeInOut(duration: 0.2)) { isAvatarPickerPresented = false }
                    },
                    onCancel: {
                        withAnimation(.easeInOut(duration: 0.2)) { isAvatarPickerPresented = false }
                    }
                )
                .interactiveOverlay { isAvatarPickerPresented = false }
                .transition(.move(edge: .bottom))
            }
        }
        .task {
            await viewModel.load()
        }
        .navigationDestination(isPresented: $isPsychologicalProfilePresented) {
            PsychologicalProfileView(service: env.profileService)
                .navigationBarBackButtonHidden()
                .toolbar(.hidden, for: .navigationBar)
        }
        .fullScreenCover(isPresented: $isMyCardsPresented) {
            MyCardsView(service: env.truthOrDareService)
        }
        .fullScreenCover(isPresented: $isResetPasswordPresented) {
            AuthFlowView(mode: .resetPassword)
        }
    }

    private var sheet: some View {
        VStack(spacing: 0) {
            header
                .padding(.top, 30)

            ScrollView {
                VStack(spacing: 34) {
                    avatarSection
                    ProfileSettingsCard(rows: settingsRows)
                        .padding(.horizontal, Layout.horizontalPadding)
                }
                .padding(.top, 26)
                .padding(.bottom, 12)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.hidden)

            logoutButton
                .padding(.bottom, 28)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.backMain)
        .clipShape(RoundedRectangle(cornerRadius: Layout.sheetCornerRadius))
    }

    private var header: some View {
        ZStack {
            Text("Profile")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Color.text)

            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Color.text.opacity(0.7))
            }
            .buttonStyle(.plain)
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(.horizontal, Layout.horizontalPadding)
    }

    private var avatarSection: some View {
        VStack(spacing: 8) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) { isAvatarPickerPresented = true }
            } label: {
                ProfileAvatarView(avatar: avatarStore.avatar, size: Layout.avatarSize)
            }
            .buttonStyle(.plain)

            Button {
                withAnimation(.easeInOut(duration: 0.2)) { isAvatarPickerPresented = true }
            } label: {
                Text("change")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color(hex: "8A5ACA"))
                    .underline()
            }
            .buttonStyle(.plain)
        }
    }

    private var settingsRows: [ProfileSettingsRow] {
        [
            ProfileSettingsRow(
                systemImage: "person.text.rectangle",
                title: "Name",
                value: viewModel.profile?.username ?? ""
            ),
            ProfileSettingsRow(
                systemImage: "envelope",
                title: "Email",
                value: viewModel.profile?.email ?? "",
                wrapsValue: true
            ),
            ProfileSettingsRow(
                systemImage: "key",
                title: "Reset password",
                action: { isResetPasswordPresented = true }
            ),
            ProfileSettingsRow(
                systemImage: "brain.head.profile",
                title: TestLanguage(locale).locale == "ru" ? "Психологический профиль" : "Psychological profile",
                action: { isPsychologicalProfilePresented = true }
            ),
            ProfileSettingsRow(
                systemImage: "rectangle.stack",
                title: "My cards",
                action: { isMyCardsPresented = true }
            ),
            ProfileSettingsRow(
                systemImage: themeStore.theme.systemImage,
                title: "Theme",
                value: themeStore.theme.title,
                action: { themeStore.select(themeStore.theme.next) }
            )
        ]
    }

    private var logoutButton: some View {
        Button {
            Task {
                await viewModel.logout()
                dismiss()
            }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                    .font(.system(size: 15, weight: .medium))
                Text("Log out")
                    .font(.system(size: 15, weight: .medium))
            }
            .foregroundStyle(.red)
        }
        .buttonStyle(.plain)
    }

}

#Preview {
    ProfileView(profileService: MockProfileService())
        .environmentObject(SessionStore())
}
