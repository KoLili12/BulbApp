//
//  ErrorScreenView.swift
//  BulbApp
//

import SwiftUI

/// Экран ошибки: 404, нет интернета или недоступно в регионе.
/// Сверху поле точек, где по «Жизни» Конвея оживает код ошибки.
struct ErrorScreenView: View {
    let kind: ErrorScreenKind
    /// Повторить запрос. Если `nil`, кнопки нет.
    var onRetry: (() -> Void)?
    /// Показывать «Exit» в шапке (когда экран открыт поверх другого).
    var showsClose = true

    @Environment(\.dismiss) private var dismiss

    private enum Layout {
        static let fieldTop: CGFloat = 40
        static let fieldHeight: CGFloat = 304
        static let buttonHeight: CGFloat = 52
        static let buttonsHorizontal: CGFloat = 29
    }

    var body: some View {
        VStack(spacing: 0) {
            header

            LifeDotField(seed: kind.seed)
                .frame(maxWidth: .infinity)
                .frame(height: Layout.fieldHeight)
                .padding(.top, Layout.fieldTop)

            VStack(spacing: 10) {
                Text(kind.title)
                    .figmaSFPro(size: 24, weight: .semibold)
                    .foregroundStyle(Color.text)

                Text(kind.message)
                    .figmaSFPro(size: 17)
                    .foregroundStyle(Color.text.opacity(0.6))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, 32)
            .padding(.top, 24)

            Spacer(minLength: 16)

            Text("tap the dots to launch a glider")
                .font(.system(size: 13))
                .foregroundStyle(Color.text.opacity(0.35))
                .padding(.bottom, 14)

            if let onRetry {
                Button(action: onRetry) {
                    Text("try again")
                        .font(.custom("Arial", size: 19).weight(.bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: Layout.buttonHeight)
                        .background(
                            Capsule()
                                .fill(Color.startAccent)
                                .shadow(color: .black.opacity(0.15), radius: 7.5, x: 0, y: 4)
                                .glossyInnerShadows(Capsule(), depth: 4)
                        )
                }
                .buttonStyle(.plain)
                .padding(.horizontal, Layout.buttonsHorizontal)
                .padding(.bottom, 4)
            }
        }
        .background(Color.backMain.ignoresSafeArea())
    }

    private var header: some View {
        HStack {
            if showsClose {
                Button {
                    dismiss()
                } label: {
                    HStack(spacing: 3) {
                        Image(systemName: "chevron.backward")
                        Text("Exit")
                    }
                    .font(.system(size: 16))
                    .foregroundStyle(Color.text.opacity(0.7))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            Spacer(minLength: 0)
        }
        .frame(height: 22)
        .padding(.horizontal, 20)
        .padding(.top, 2)
    }
}

#Preview("404") {
    ErrorScreenView(kind: .notFound, onRetry: {})
}

#Preview("Offline") {
    ErrorScreenView(kind: .offline, onRetry: {})
}

#Preview("Region") {
    ErrorScreenView(kind: .unavailableInRegion)
}

#Preview("404 · Dark") {
    ErrorScreenView(kind: .notFound, onRetry: {})
        .preferredColorScheme(.dark)
}
