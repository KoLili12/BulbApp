//
//  DotJoystickField.swift
//  BulbApp
//

import SwiftUI
import UIKit

/// Шкала согласия с подвижным стиком и подписью текущего ответа.
struct DotJoystickField: View {
    static let fieldHeight: CGFloat = 274

    /// Смещение стика от центра поля.
    @Binding var offset: CGSize
    var onDragStarted: () -> Void = {}
    var onDragEnded: (_ moved: Bool) -> Void = { _ in }

    @State private var isSettling = false

    @State private var simulation = DotFieldSimulation()
    @State private var haptics = DotTouchHaptics()
    @State private var dragStartOffset: CGSize?

    private var isDragging: Bool { dragStartOffset != nil }

    var body: some View {
        GeometryReader { proxy in
            let center = CGPoint(x: proxy.size.width / 2, y: proxy.size.height / 2)

            let answer = TestGameViewModel.answerValue(offset: offset, fieldWidth: proxy.size.width)
            let label = Self.label(for: answer)

            ZStack {
                TimelineView(.animation(paused: !isDragging && !isSettling)) { timeline in
                    Canvas { context, size in
                        simulation.configure(size: size)
                        simulation.step(to: timeline.date)
                        drawDots(in: &context)
                    }
                }
                .allowsHitTesting(false)

                Text(label)
                    .figmaSFPro(size: 20, weight: .medium)
                    .foregroundStyle(Color.startAccent)
                    .contentTransition(.opacity)
                    .animation(.easeOut(duration: 0.15), value: label)
                    .position(x: center.x, y: center.y - 122)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)

                JoystickKnob(isPressed: isDragging)
                    .accessibilityValue(Text(label))
                    .position(x: center.x + offset.width, y: center.y + offset.height)
                    .gesture(dragGesture(center: center))
            }
            .task(id: isDragging) {
                guard !isDragging, isSettling else { return }
                // Дать точкам вернуться на место и остановить отрисовку в покое.
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled else { return }
                isSettling = false
            }
        }
    }

    static func label(for value: Double) -> String {
        switch value {
        case ...(-0.8): "Disagree"
        case ..<(-0.2): "Kinda disagree"
        case ...0.2: "Not sure"
        case ..<0.8: "Kinda agree"
        default: "Agree"
        }
    }

    private func dragGesture(center: CGPoint) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                let start = dragStartOffset ?? offset
                if dragStartOffset == nil {
                    onDragStarted()
                    isSettling = false
                    dragStartOffset = start
                    simulation.isPulling = true
                    haptics.prepare()
                }

                let proposed = CGPoint(
                    x: center.x + start.width + value.translation.width,
                    y: center.y + start.height + value.translation.height
                )
                let knob = simulation.clampKnob(proposed)
                simulation.knob = knob
                offset = CGSize(width: knob.x - center.x, height: knob.y - center.y)

                haptics.update(touching: simulation.dotsTouched(byKnobAt: knob))
            }
            .onEnded { _ in
                let moved = dragStartOffset != offset
                isSettling = true
                dragStartOffset = nil
                simulation.isPulling = false
                haptics.reset()
                onDragEnded(moved)
            }
    }

    private func drawDots(in context: inout GraphicsContext) {
        var path = Path()
        for dot in simulation.dots {
            let position = dot.position
            // Притянутая точка чуть подрастает — так видно, что её «зацепило».
            let stretch = min(dot.displacement / DotFieldSimulation.maxPull, 1)
            let diameter = Self.dotDiameter * (1 + stretch * 0.45)
            let rect = CGRect(
                x: position.x - diameter / 2,
                y: position.y - diameter / 2,
                width: diameter,
                height: diameter
            )
            path.addEllipse(in: rect)
        }
        context.fill(path, with: .color(Self.dotColor))
    }

    private static let dotColor = Color(lightHex: "CECECE", darkHex: "66666B")
    private static let dotDiameter: CGFloat = 3.6
}

// MARK: - Knob

/// Стик из макета: светлый круг 74pt с мягкой тенью и объёмом.
private struct JoystickKnob: View {
    let isPressed: Bool

    var body: some View {
        Circle()
            .fill(Color(lightHex: "F8F8F8", darkHex: "34343A"))
            .shadow(color: .black.opacity(0.1), radius: 4.05, x: 0, y: 2)
            .glossyInnerShadows(Circle(), depth: 2)
            .frame(width: DotFieldSimulation.knobDiameter, height: DotFieldSimulation.knobDiameter)
            .scaleEffect(isPressed ? 1.06 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
            // Ловим касание чуть шире самого круга, чтобы стик было легко схватить.
            .padding(12)
            .contentShape(Circle())
            .accessibilityLabel("Answer")
    }
}

// MARK: - Simulation

/// Точки на пружинах. Обычный класс без наблюдения: его шагает `TimelineView`,
/// а SwiftUI не должен перерисовываться от каждого шага.
final class DotFieldSimulation {
    struct Dot {
        let rest: CGPoint
        var offset: CGVector = .zero
        var velocity: CGVector = .zero

        var position: CGPoint { CGPoint(x: rest.x + offset.dx, y: rest.y + offset.dy) }
        var displacement: CGFloat { hypot(offset.dx, offset.dy) }
    }

    // Форма облака — «песочные часы» на боку: в середине оно почти ровное (±32pt),
    // а ближе к краям экрана резко раскрывается вверх и вниз (до ±81pt).
    static let knobDiameter: CGFloat = 74
    static let maxPull: CGFloat = 14
    private static let edgeInset: CGFloat = 6.9
    private static let outerHalfHeight: CGFloat = 81.3
    private static let innerHalfHeight: CGFloat = 32
    /// Чем больше степень, тем дольше края остаются плоскими и тем круче загибаются у бортов.
    private static let flareExponent: CGFloat = 3.5

    /// Радиус, на котором притяжение сильнее всего — сразу за краем стика.
    private static let pullRadius: CGFloat = 48
    private static let stiffness: CGFloat = 220
    private static let damping: CGFloat = 16

    private(set) var dots: [Dot] = []
    private var size: CGSize = .zero
    private var lastStep: Date?

    var knob: CGPoint = .zero
    var isPulling = false

    private var center: CGPoint { CGPoint(x: size.width / 2, y: size.height / 2) }
    /// Расстояние от центра до самой дальней колонки.
    private var outerDistance: CGFloat { max(size.width / 2 - Self.edgeInset, 0) }

    func configure(size: CGSize) {
        guard size != self.size, size.width > 0 else { return }
        self.size = size
        knob = center

        // 25 колонок по 5 точек. Средний ряд прямой, остальные расходятся к краям.
        dots = (-12...12).flatMap { column -> [Dot] in
            let dx = outerDistance * CGFloat(column) / 12
            let spacing = halfHeight(atDistance: abs(dx)) / 2
            return (-2...2).map { row in
                Dot(rest: CGPoint(x: center.x + dx, y: center.y + CGFloat(row) * spacing))
            }
        }
    }

    /// Полувысота облака на расстоянии `distance` от центра: вогнутые края,
    /// у центра облако уже, к краям экрана — шире.
    func halfHeight(atDistance distance: CGFloat) -> CGFloat {
        let t = min(max(distance / max(outerDistance, 1), 0), 1)
        return Self.innerHalfHeight + (Self.outerHalfHeight - Self.innerHalfHeight) * pow(t, Self.flareExponent)
    }

    /// Держит стик внутри облака точек: по бокам — целиком на экране,
    /// сверху и снизу — не дальше, чем на ~0.3 диаметра за крайний ряд.
    /// Насколько стик уходит от центра по горизонтали на поле ширины `width`:
    /// крайнее положение — ответ −1 или 1.
    static func maxHorizontalOffset(width: CGFloat) -> CGFloat {
        max(width / 2 - knobDiameter / 2 - 4, 0)
    }

    func clampKnob(_ point: CGPoint) -> CGPoint {
        let maxDX = Self.maxHorizontalOffset(width: size.width)
        let dx = min(max(point.x - center.x, -maxDX), maxDX)
        let maxDY = max(halfHeight(atDistance: abs(dx)) - Self.knobDiameter / 2 * 0.4, 0)
        let dy = min(max(point.y - center.y, -maxDY), maxDY)
        return CGPoint(x: center.x + dx, y: center.y + dy)
    }

    /// Точки, которых сейчас касается край стика.
    func dotsTouched(byKnobAt knob: CGPoint) -> Set<Int> {
        let radius = Self.knobDiameter / 2 + 2
        var touched = Set<Int>()
        for (index, dot) in dots.enumerated()
        where hypot(dot.rest.x - knob.x, dot.rest.y - knob.y) < radius {
            touched.insert(index)
        }
        return touched
    }

    func step(to date: Date) {
        defer { lastStep = date }
        guard let lastStep else { return }
        // После паузы (фон, перерисовка) не прыгаем на большой шаг.
        let elapsed = min(CGFloat(date.timeIntervalSince(lastStep)), 1 / 30)
        guard elapsed > 0 else { return }

        let substeps = 2
        let dt = elapsed / CGFloat(substeps)
        for _ in 0..<substeps {
            for index in dots.indices {
                let target = isPulling ? pullOffset(for: dots[index].rest) : .zero
                var dot = dots[index]
                let ax = Self.stiffness * (target.dx - dot.offset.dx) - Self.damping * dot.velocity.dx
                let ay = Self.stiffness * (target.dy - dot.offset.dy) - Self.damping * dot.velocity.dy
                dot.velocity.dx += ax * dt
                dot.velocity.dy += ay * dt
                dot.offset.dx += dot.velocity.dx * dt
                dot.offset.dy += dot.velocity.dy * dt
                dots[index] = dot
            }
        }
    }

    /// Куда тянет точку стик: под самим стиком точка почти не двигается,
    /// сильнее всего тянутся точки сразу за его краем, дальние — едва-едва.
    private func pullOffset(for rest: CGPoint) -> CGVector {
        let dx = knob.x - rest.x
        let dy = knob.y - rest.y
        let distance = hypot(dx, dy)
        guard distance > 0.001 else { return .zero }

        let r = distance / Self.pullRadius
        let magnitude = min(Self.maxPull * r * exp(0.5 * (1 - r * r)), distance)
        return CGVector(dx: dx / distance * magnitude, dy: dy / distance * magnitude)
    }
}

// MARK: - Haptics

/// Лёгкие «тики», когда край стика задевает новую точку.
final class DotTouchHaptics {
    private let generator = UIImpactFeedbackGenerator(style: .light)
    private var touching = Set<Int>()
    private var lastFire = Date.distantPast
    /// Не чаще ~30 раз в секунду, иначе тики сливаются в сплошное жужжание.
    private let minInterval: TimeInterval = 0.033

    func prepare() {
        generator.prepare()
    }

    func update(touching current: Set<Int>) {
        let entered = current.subtracting(touching).count
        touching = current
        guard entered > 0 else { return }

        let now = Date()
        guard now.timeIntervalSince(lastFire) >= minInterval else { return }
        lastFire = now

        let intensity = min(0.45 + CGFloat(entered) * 0.1, 0.8)
        generator.impactOccurred(intensity: intensity)
        generator.prepare()
    }

    func reset() {
        touching.removeAll()
    }
}

#Preview {
    @Previewable @State var offset = CGSize.zero
    DotJoystickField(offset: $offset)
        .frame(height: DotJoystickField.fieldHeight)
        .background(Color.backMain)
}
