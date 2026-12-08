//
//  DotJoystickField.swift
//  BulbApp
//

import SwiftUI
import UIKit

/// Поле из двух «облаков» точек со стиком посередине. Стик двигается только
/// в пределах облака; пока его тянут, ближние точки притягиваются к нему,
/// а отпущенные или оставшиеся позади пружинят обратно на место.
struct DotJoystickField: View {
    /// Смещение стика от центра поля.
    @Binding var offset: CGSize

    @State private var simulation = DotFieldSimulation()
    @State private var haptics = DotTouchHaptics()
    @State private var dragStartOffset: CGSize?

    private var isDragging: Bool { dragStartOffset != nil }

    var body: some View {
        GeometryReader { proxy in
            let center = CGPoint(x: proxy.size.width / 2, y: proxy.size.height / 2)

            ZStack {
                TimelineView(.animation) { timeline in
                    Canvas { context, size in
                        simulation.step(to: timeline.date)
                        drawDots(in: &context)
                    }
                }
                .allowsHitTesting(false)

                JoystickKnob(isPressed: isDragging)
                    .position(x: center.x + offset.width, y: center.y + offset.height)
                    .gesture(dragGesture(center: center))
            }
            .onAppear { simulation.configure(size: proxy.size) }
            .onChange(of: proxy.size) { _, size in simulation.configure(size: size) }
        }
    }

    private func dragGesture(center: CGPoint) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                let start = dragStartOffset ?? offset
                if dragStartOffset == nil {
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
                dragStartOffset = nil
                simulation.isPulling = false
                haptics.reset()
            }
    }

    private func drawDots(in context: inout GraphicsContext) {
        let color = GraphicsContext.Shading.color(Self.dotColor)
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
            context.fill(Path(ellipseIn: rect), with: color)
        }
    }

    /// #ADADAD: в макете слой облака с прозрачностью 0.46, каждая точка — 0.88.
    private static let dotColor = Color(red: 173 / 255, green: 173 / 255, blue: 173 / 255).opacity(0.46 * 0.88)
    private static let dotDiameter: CGFloat = 3.8
}

// MARK: - Knob

/// Стик из макета: светлый круг 77pt с мягкой тенью и объёмом.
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
    // По ней ограничиваем ход стика; сами точки — из макета (`designDots`).
    static let knobDiameter: CGFloat = 77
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
    private var outerDistance: CGFloat { size.width / 2 - Self.edgeInset }

    func configure(size: CGSize) {
        guard size != self.size, size.width > 0 else { return }
        self.size = size
        knob = center

        // Точки — ровно те, что в макете (два зеркальных «облака» по 393 pt,
        // наложенные друг на друга). На экранах другой ширины растягиваем по X.
        let scaleX = size.width / Self.designWidth
        dots = Self.designDots.map { point in
            Dot(rest: CGPoint(x: center.x + point.x * scaleX, y: center.y + point.y))
        }
    }

    /// Ширина экрана в макете.
    private static let designWidth: CGFloat = 393

    /// Центры точек из макета относительно центра поля (поле 393 × 304, центр — под стиком).
    private static let designDots: [CGPoint] = [
        (-92.2, -65.2), (-92.2, -43.4), (-92.2, -21.6), (-92.2, 0.2), (-92.2, 22.0), (-92.2, 43.8), (-92.2, 65.6), 
        (-75.7, -63.2), (-75.7, -42.4), (-75.7, -21.6), (-75.7, -0.8), (-75.7, 20.0), (-75.7, 40.8), (-75.7, 61.6), 
        (-59.1, -60.2), (-59.1, -40.4), (-59.1, -20.6), (-59.1, -0.8), (-59.1, 19.0), (-59.1, 38.8), (-59.1, 58.6), 
        (-42.6, -57.0), (-42.6, -19.0), (-42.6, 0.0), (-42.6, 19.0), (-40.6, -36.1), (-40.6, 50.9), (-38.6, 33.9), 
        (-26.0, -38.0), (-26.0, -19.0), (-26.0, 0.0), (-26.0, 19.0), (-26.0, 38.0), (-25.6, -50.1), (-25.6, 50.9), 
        (-11.0, -38.0), (-11.0, -19.0), (-11.0, 0.0), (-11.0, 19.0), (-11.0, 38.0), (-10.6, -49.1), (-10.6, 50.9), 
        (5.5, -38.0), (5.5, -19.0), (5.5, 0.0), (5.5, 19.0), (5.5, 38.0), (5.9, -49.1), (5.9, 50.9), (18.4, -53.1), 
        (21.4, 52.9), (22.0, -38.0), (22.0, -19.0), (22.0, 0.0), (22.0, 19.0), (22.0, 38.0), (-172.6, -84.1), 
        (-172.6, 83.9), (34.4, -36.1), (34.4, 34.9), (36.4, 54.9), (38.6, -57.0), (38.6, -19.0), (38.6, 0.0), (38.6, 
        19.0), (-172.2, -52.4), (-172.2, -25.6), (-172.2, 1.2), (-172.2, 28.0), (-172.2, 54.8), (55.1, -60.2), (55.1, 
        -40.4), (55.1, -20.6), (55.1, -0.8), (55.1, 19.0), (55.1, 38.8), (55.1, 58.6), (71.7, -63.2), (71.7, -42.4), 
        (71.7, -21.6), (71.7, -0.8), (71.7, 20.0), (71.7, 40.8), (71.7, 61.6), (88.2, -65.2), (88.2, -43.4), (88.2, 
        -21.6), (88.2, 0.2), (88.2, 22.0), (88.2, 43.8), (88.2, 65.6), (104.2, -68.2), (104.2, -45.4), (104.2, 
        -22.6), (104.2, 0.2), (104.2, 23.0), (104.2, 45.8), (104.2, 68.6), (120.2, -70.2), (120.2, -46.4), (120.2, 
        -22.6), (120.2, 1.2), (120.2, 25.0), (120.2, 48.8), (120.2, 72.6), (136.2, -73.2), (136.2, -48.4), (136.2, 
        -23.6), (136.2, 1.2), (136.2, 26.0), (136.2, 50.8), (136.2, 75.6), (152.2, -76.2), (152.2, -50.4), (152.2, 
        -24.6), (152.2, 1.2), (152.2, 27.0), (152.2, 52.8), (152.2, 78.6), (166.4, 83.9), (168.2, -52.4), (168.2, 
        -25.6), (168.2, 1.2), (168.2, 28.0), (168.2, 54.8), (168.4, -82.1), (185.2, -27.6), (185.2, 1.2), (185.2, 
        30.0), (185.2, 58.8), (185.4, -99.1), (185.4, -62.1), (185.4, 95.9), (-156.2, -76.2), (-156.2, -50.4), 
        (-156.2, -24.6), (-156.2, 1.2), (-156.2, 27.0), (-156.2, 52.8), (-156.2, 78.6), (-140.2, -73.2), (-140.2, 
        -48.4), (-140.2, -23.6), (-140.2, 1.2), (-140.2, 26.0), (-140.2, 50.8), (-140.2, 75.6), (-189.6, -93.1), 
        (-189.6, 90.9), (-189.2, -56.4), (-189.2, -27.6), (-189.2, 1.2), (-189.2, 30.0), (-189.2, 58.8), (-124.2, 
        -70.2), (-124.2, -46.4), (-124.2, -22.6), (-124.2, 1.2), (-124.2, 25.0), (-124.2, 48.8), (-124.2, 72.6), 
        (-108.2, -68.2), (-108.2, -45.4), (-108.2, -22.6), (-108.2, 0.2), (-108.2, 23.0), (-108.2, 45.8), (-108.2, 
        68.6)
    ].map { CGPoint(x: $0.0, y: $0.1) }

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
        .frame(height: 304)
        .background(Color.backMain)
}
