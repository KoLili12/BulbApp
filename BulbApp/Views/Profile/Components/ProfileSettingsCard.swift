//
//  ProfileSettingsCard.swift
//  BulbApp
//
//  Created by Николай Жирнов on 22.09.2026.
//

import SwiftUI

/// Строка карточки настроек профиля: иконка, подпись и опционально значение справа.
struct ProfileSettingsRow: Identifiable {
    let id = UUID()
    let systemImage: String
    let title: String
    var value: String?
    var wrapsValue = false
    var action: (() -> Void)?
}

/// Карточка настроек из макета: скругление 32, внутренние тени и разделители.
struct ProfileSettingsCard: View {
    let rows: [ProfileSettingsRow]

    private let cornerRadius: CGFloat = 32
    private let rowHeight: CGFloat = 56
    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: cornerRadius)
    }

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                if index > 0 {
                    Rectangle()
                        .fill(Color.text.opacity(0.2))
                        .frame(height: 1)
                }

                rowView(row)
            }
        }
        .background(Color.backgroundButCateg)
        .clipShape(shape)
        .overlay(innerShadows)
    }

    @ViewBuilder
    private func rowView(_ row: ProfileSettingsRow) -> some View {
        let content = HStack(spacing: 8) {
            Image(systemName: row.systemImage)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(Color.text)

            Text(row.title)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(Color.text)

            Spacer(minLength: 12)

            if let value = row.value {
                Text(value)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Color.text)
                    .lineLimit(row.wrapsValue ? nil : 1)
                    .multilineTextAlignment(.trailing)
                    .fixedSize(horizontal: false, vertical: row.wrapsValue)
                    .truncationMode(.middle)
            }
        }
        .padding(.horizontal, 23)
        .padding(.vertical, row.wrapsValue ? 10 : 0)
        .frame(minHeight: rowHeight)
        .contentShape(Rectangle())

        if let action = row.action {
            Button(action: action) { content }
                .buttonStyle(.plain)
        } else {
            content
        }
    }

    private var innerShadows: some View {
        ZStack {
            shape
                .stroke(Color.glossHighlight, lineWidth: 6)
                .blur(radius: 4)
                .offset(y: 3)
                .mask(shape)

            shape
                .stroke(Color.glossShade, lineWidth: 6)
                .blur(radius: 4)
                .offset(y: -3)
                .mask(shape)
        }
        .allowsHitTesting(false)
    }
}

#Preview {
    ProfileSettingsCard(rows: [
        ProfileSettingsRow(systemImage: "person.text.rectangle", title: "Name", value: "Vovik"),
        ProfileSettingsRow(systemImage: "envelope", title: "Email", value: "very.long.email.address+profile@example.com", wrapsValue: true),
        ProfileSettingsRow(systemImage: "key", title: "Reset password", action: {}),
        ProfileSettingsRow(systemImage: "bookmark", title: "Saved", action: {})
    ])
    .padding(22)
    .background(Color.white)
}
