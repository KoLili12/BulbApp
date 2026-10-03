//
//  AvatarPickerView.swift
//  BulbApp
//
//  Created by Николай Жирнов on 22.09.2026.
//

import SwiftUI

/// Выбор аватара: вертикальная лента иконок и горизонтальная лента цветов,
/// которые пересекаются в центре — там и собирается аватар.
struct AvatarPickerView: View {
    let initialAvatar: Avatar
    let onSave: (Avatar) -> Void
    let onCancel: () -> Void

    @State private var icon: AvatarIcon?
    @State private var color: AvatarColor?

    /// Размеры из макета.
    private let colorSize: CGFloat = 128
    private let colorSpacing: CGFloat = 6.5
    /// Полоса цветов выше самих кружков: иначе ScrollView срезает их тень.
    private var colorStripHeight: CGFloat { colorSize + 32 }
    private let iconSize: CGFloat = 87
    private let iconSpacing: CGFloat = 43
    /// Ширина колонки иконок: всё, что вне её, остаётся ленте цветов.
    private let iconColumnWidth: CGFloat = 140
    private let fadeColor = Color(hex: "F8F8F8")

    init(
        initialAvatar: Avatar,
        onSave: @escaping (Avatar) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.initialAvatar = initialAvatar
        self.onSave = onSave
        self.onCancel = onCancel
        _icon = State(initialValue: initialAvatar.icon)
        _color = State(initialValue: initialAvatar.color)
    }

    /// Во сколько раз мельче элемент на расстоянии 0, 1, 2… от выбранного.
    private static let colorScales: [CGFloat] = [1, 0.75, 0.63]
    private static let iconScales: [CGFloat] = [1, 0.85, 0.72, 0.62]
    /// Дальше двух шагов иконки гаснут — в макете они выключены совсем.
    private static let iconOpacities: [Double] = [1, 1, 1, 0]

    private var selectedIconIndex: Int? {
        AvatarIcon.allCases.firstIndex(of: icon ?? initialAvatar.icon)
    }

    private var selectedColorIndex: Int? {
        AvatarColor.allCases.firstIndex(of: color ?? initialAvatar.color)
    }

    private func scale(at index: Int, selected: Int?, steps: [CGFloat]) -> CGFloat {
        guard let selected else { return steps[0] }
        return steps[min(abs(index - selected), steps.count - 1)]
    }

    private func opacity(at index: Int, selected: Int?, steps: [Double]) -> Double {
        guard let selected else { return steps[0] }
        return steps[min(abs(index - selected), steps.count - 1)]
    }

    private var selection: Avatar {
        Avatar(
            icon: icon ?? initialAvatar.icon,
            color: color ?? initialAvatar.color
        )
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                // Тонировка поверх размытого профиля — как в макете:
                // backdrop-blur 7.5 делает сам ProfileView, здесь только заливка.
                Color(hex: "F3F3F3").opacity(0.6)

                colorStrip(width: proxy.size.width)
                    .frame(height: colorStripHeight)
                    .frame(maxHeight: .infinity, alignment: .center)

                iconStrip(size: proxy.size)

                edgeFades
                    .allowsHitTesting(false)

                chrome
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .clipped()
        }
        .ignoresSafeArea()
    }

    /// Горизонтальная лента цветов — кружок в центре и есть выбранный.
    private func colorStrip(width: CGFloat) -> some View {
        ScrollViewReader { reader in
            ScrollView(.horizontal) {
                LazyHStack(spacing: colorSpacing) {
                    ForEach(Array(AvatarColor.allCases.enumerated()), id: \.element) { index, item in
                        Circle()
                            .fill(item.color)
                            .frame(width: colorSize, height: colorSize)
                            .shadow(color: .black.opacity(0.15), radius: 7.5, x: 0, y: 4)
                            // В макете 128 в центре, 96 у соседа, 81 у следующего.
                            .scaleEffect(scale(at: index, selected: selectedColorIndex, steps: Self.colorScales))
                            .animation(.easeOut(duration: 0.2), value: selectedColorIndex)
                            .id(item)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollIndicators(.hidden)
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: $color, anchor: .center)
            .contentMargins(.horizontal, max((width - colorSize) / 2, 0), for: .scrollContent)
            .onAppear { reader.scrollTo(initialAvatar.color, anchor: .center) }
        }
    }

    /// Вертикальная лента иконок.
    private func iconStrip(size: CGSize) -> some View {
        ScrollViewReader { reader in
            ScrollView(.vertical) {
                LazyVStack(spacing: iconSpacing) {
                    ForEach(Array(AvatarIcon.allCases.enumerated()), id: \.element) { index, item in
                        Image(item.image)
                            .resizable()
                            .scaledToFit()
                            .frame(width: iconSize, height: iconSize)
                            .scaleEffect(scale(at: index, selected: selectedIconIndex, steps: Self.iconScales))
                            .opacity(opacity(at: index, selected: selectedIconIndex, steps: Self.iconOpacities))
                            .animation(.easeOut(duration: 0.2), value: selectedIconIndex)
                            .id(item)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollIndicators(.hidden)
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: $icon, anchor: .center)
            .contentMargins(.vertical, max((size.height - iconSize) / 2, 0), for: .scrollContent)
            .onAppear { reader.scrollTo(initialAvatar.icon, anchor: .center) }
        }
        .frame(width: iconColumnWidth)
        // В полосе цветов жесты достаются ленте цветов, которая лежит ниже,
        // иначе вертикальный скролл съедал бы горизонтальные свайпы.
        .contentShape(
            RectangleWithHole(
                hole: CGRect(
                    x: 0,
                    y: (size.height - colorStripHeight) / 2,
                    width: iconColumnWidth,
                    height: colorStripHeight
                )
            )
        )
    }

    /// Крестик сверху и кнопка save снизу.
    private var chrome: some View {
        VStack(spacing: 0) {
            Button(action: onCancel) {
                Image(systemName: "xmark")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Color.text.opacity(0.7))
            }
            .buttonStyle(.plain)
            .frame(maxWidth: .infinity, alignment: .trailing)
            .padding(.horizontal, 22)
            .padding(.top, 81)

            Spacer()

            Button {
                onSave(selection)
            } label: {
                Text("save")
                    .font(.system(size: 19, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(Color(hex: "8A5ACA"))
                    .clipShape(Capsule())
                    .overlay(saveButtonInnerShadows)
                    .shadow(color: .black.opacity(0.15), radius: 7.5, x: 0, y: 4)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 31)
            .padding(.bottom, 31)
        }
    }

    /// Растушёвка по краям, чтобы соседние элементы уходили в фон.
    private var edgeFades: some View {
        ZStack {
            LinearGradient(colors: [fadeColor, fadeColor.opacity(0)], startPoint: .top, endPoint: .bottom)
                .frame(height: 210)
                .opacity(0.7)
                .frame(maxHeight: .infinity, alignment: .top)

            // Нижняя растушёвка в макете плотнее: к 57% высоты она уже сплошная,
            // поэтому под кнопкой save иконки не выглядывают.
            LinearGradient(
                stops: [
                    .init(color: fadeColor.opacity(0), location: 0),
                    .init(color: fadeColor, location: 0.57),
                    .init(color: fadeColor, location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 240)
            .opacity(0.7)
            .frame(maxHeight: .infinity, alignment: .bottom)

            LinearGradient(colors: [fadeColor, fadeColor.opacity(0)], startPoint: .leading, endPoint: .trailing)
                .frame(width: 76)
                .opacity(0.7)
                .frame(maxWidth: .infinity, alignment: .leading)

            LinearGradient(colors: [fadeColor.opacity(0), fadeColor], startPoint: .leading, endPoint: .trailing)
                .frame(width: 76)
                .opacity(0.7)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }

    private var saveButtonInnerShadows: some View {
        ZStack {
            Capsule()
                .stroke(Color.white.opacity(0.4), lineWidth: 8)
                .blur(radius: 4)
                .offset(y: 4)
                .mask(Capsule())

            Capsule()
                .stroke(Color.black.opacity(0.25), lineWidth: 8)
                .blur(radius: 4)
                .offset(y: -4)
                .mask(Capsule())
        }
        .allowsHitTesting(false)
    }
}

#Preview {
    AvatarPickerView(
        initialAvatar: Avatar(icon: .daisy, color: .green),
        onSave: { _ in },
        onCancel: {}
    )
}

/// Прямоугольник с вырезом: вырез обходится в обратном направлении,
/// поэтому не попадает в область касания.
private struct RectangleWithHole: Shape {
    let hole: CGRect

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addRect(rect)
        path.move(to: CGPoint(x: hole.minX, y: hole.minY))
        path.addLine(to: CGPoint(x: hole.minX, y: hole.maxY))
        path.addLine(to: CGPoint(x: hole.maxX, y: hole.maxY))
        path.addLine(to: CGPoint(x: hole.maxX, y: hole.minY))
        path.closeSubpath()
        return path
    }
}
