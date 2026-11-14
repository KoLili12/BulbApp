//
//  AvatarPickerView.swift
//  BulbApp
//
//  Created by Николай Жирнов on 22.09.2026.
//

import SwiftUI

/// Выбор аватара: вертикальная лента иконок и горизонтальная лента цветов,
/// которые пересекаются в центре — там и собирается аватар.
///
/// Обе ленты зациклены: набор повторяется `loopCount` раз, а стартуем из
/// среднего повтора. Когда прокрутка останавливается, лента без анимации
/// перескакивает на тот же элемент в среднем повторе — картинка при этом
/// не меняется, а запас в обе стороны восстанавливается, так что листать
/// по кругу можно бесконечно. Позиция в ленте — сквозной индекс, сам элемент
/// берётся по остатку от деления.
struct AvatarPickerView: View {
    let initialAvatar: Avatar
    let onSave: (Avatar) -> Void
    let onCancel: () -> Void

    @State private var iconIndex: Int?
    @State private var colorIndex: Int?

    private static let icons = AvatarIcon.allCases
    private static let colors = AvatarColor.allCases
    /// Сколько раз повторяется набор. Стеки не ленивые: с ленивыми привязка
    /// к элементу считается по оценочным размерам и лента встаёт мимо центра.
    private static let loopCount = 9

    /// Сквозной индекс в среднем повторе для элемента с номером `offset` в наборе.
    private static func middleIndex(offset: Int, count: Int) -> Int {
        (loopCount / 2) * count + offset
    }

    private static func middleIndex<T: Equatable>(of item: T, in items: [T]) -> Int {
        middleIndex(offset: items.firstIndex(of: item) ?? 0, count: items.count)
    }

    /// Расстояние между индексами по кругу: одинаковые элементы из разных
    /// повторов выглядят одинаково, поэтому перескок в середину не виден.
    private static func loopDistance(_ a: Int, _ b: Int, count: Int) -> Int {
        let diff = abs(a - b) % count
        return min(diff, count - diff)
    }

    /// Возвращает ленту в средний повтор, не меняя выбранный элемент.
    private func recenter(_ index: Binding<Int?>, fallback: Int, count: Int) {
        let current = index.wrappedValue ?? fallback
        let target = Self.middleIndex(offset: current % count, count: count)
        guard target != current else { return }

        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) { index.wrappedValue = target }
    }

    private let initialIconIndex: Int
    private let initialColorIndex: Int

    /// Размеры из макета.
    private let colorSize: CGFloat = 128
    private let colorSpacing: CGFloat = 6.5
    /// Полоса цветов выше самих кружков: иначе ScrollView срезает их тень.
    private var colorStripHeight: CGFloat { colorSize + 32 }
    private let iconSize: CGFloat = 87
    private let iconSpacing: CGFloat = 43
    /// Ширина колонки иконок: всё, что вне её, остаётся ленте цветов.
    private let iconColumnWidth: CGFloat = 140
    private let fadeColor = Color(lightHex: "F8F8F8", darkHex: "0F0F11")

    init(
        initialAvatar: Avatar,
        onSave: @escaping (Avatar) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.initialAvatar = initialAvatar
        self.onSave = onSave
        self.onCancel = onCancel
        initialIconIndex = Self.middleIndex(of: initialAvatar.icon, in: Self.icons)
        initialColorIndex = Self.middleIndex(of: initialAvatar.color, in: Self.colors)
        _iconIndex = State(initialValue: initialIconIndex)
        _colorIndex = State(initialValue: initialColorIndex)
    }

    /// Во сколько раз мельче элемент на расстоянии 0, 1, 2… от выбранного.
    private static let colorScales: [CGFloat] = [1, 0.75, 0.63]
    private static let iconScales: [CGFloat] = [1, 0.85, 0.72, 0.62]
    /// Дальше двух шагов иконки гаснут — в макете они выключены совсем.
    private static let iconOpacities: [Double] = [1, 1, 1, 0]

    private var selectedIconIndex: Int { iconIndex ?? initialIconIndex }
    private var selectedColorIndex: Int { colorIndex ?? initialColorIndex }

    /// Значение для элемента на расстоянии 0, 1, 2… от выбранного.
    private func step<Value>(at index: Int, selected: Int, count: Int, steps: [Value]) -> Value {
        steps[min(Self.loopDistance(index, selected, count: count), steps.count - 1)]
    }

    private var selection: Avatar {
        Avatar(
            icon: Self.icons[selectedIconIndex % Self.icons.count],
            color: Self.colors[selectedColorIndex % Self.colors.count]
        )
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                // Тонировка поверх размытого профиля — как в макете:
                // backdrop-blur 7.5 делает сам ProfileView, здесь только заливка.
                Color(lightHex: "F3F3F3", darkHex: "0A0A0C").opacity(0.6)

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
                HStack(spacing: colorSpacing) {
                    ForEach(0..<Self.colors.count * Self.loopCount, id: \.self) { index in
                        Circle()
                            .fill(Self.colors[index % Self.colors.count].color)
                            .frame(width: colorSize, height: colorSize)
                            .shadow(color: .black.opacity(0.15), radius: 7.5, x: 0, y: 4)
                            // В макете 128 в центре, 96 у соседа, 81 у следующего.
                            .scaleEffect(step(at: index, selected: selectedColorIndex, count: Self.colors.count, steps: Self.colorScales))
                            .animation(.easeOut(duration: 0.2), value: selectedColorIndex)
                            .id(index)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollIndicators(.hidden)
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: $colorIndex, anchor: .center)
            .contentMargins(.horizontal, max((width - colorSize) / 2, 0), for: .scrollContent)
            .onAppear { reader.scrollTo(initialColorIndex, anchor: .center) }
            .onScrollPhaseChange { _, phase in
                if phase == .idle {
                    recenter($colorIndex, fallback: initialColorIndex, count: Self.colors.count)
                }
            }
        }
    }

    /// Вертикальная лента иконок.
    private func iconStrip(size: CGSize) -> some View {
        ScrollViewReader { reader in
            ScrollView(.vertical) {
                VStack(spacing: iconSpacing) {
                    ForEach(0..<Self.icons.count * Self.loopCount, id: \.self) { index in
                        Image(Self.icons[index % Self.icons.count].image)
                            .resizable()
                            .scaledToFit()
                            .frame(width: iconSize, height: iconSize)
                            .scaleEffect(step(at: index, selected: selectedIconIndex, count: Self.icons.count, steps: Self.iconScales))
                            .opacity(step(at: index, selected: selectedIconIndex, count: Self.icons.count, steps: Self.iconOpacities))
                            .animation(.easeOut(duration: 0.2), value: selectedIconIndex)
                            .id(index)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollIndicators(.hidden)
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: $iconIndex, anchor: .center)
            .contentMargins(.vertical, max((size.height - iconSize) / 2, 0), for: .scrollContent)
            .onAppear { reader.scrollTo(initialIconIndex, anchor: .center) }
            .onScrollPhaseChange { _, phase in
                if phase == .idle {
                    recenter($iconIndex, fallback: initialIconIndex, count: Self.icons.count)
                }
            }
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
