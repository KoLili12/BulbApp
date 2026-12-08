//
//  LifeDotField.swift
//  BulbApp
//

import SwiftUI

/// Поле точек, по которому идёт игра «Жизнь» Конвея. Стартует с надписи
/// (например, «404»), через пару секунд надпись оживает и расползается.
/// Тап по полю подбрасывает глайдер. Когда жизнь вымирает или зацикливается,
/// надпись появляется снова.
struct LifeDotField: View {
    let seed: String

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var life = LifeSimulation()

    var body: some View {
        GeometryReader { proxy in
            TimelineView(.animation) { timeline in
                Canvas { context, _ in
                    life.isFrozen = reduceMotion
                    life.step(to: timeline.date)
                    draw(in: &context)
                }
            }
            .contentShape(Rectangle())
            .gesture(
                SpatialTapGesture().onEnded { value in
                    life.spawnGlider(at: value.location)
                }
            )
            .onAppear { life.configure(size: proxy.size, seed: seed) }
            .onChange(of: proxy.size) { _, size in life.configure(size: size, seed: seed) }
            .onChange(of: seed) { _, seed in life.configure(size: proxy.size, seed: seed) }
        }
        // Овальное поле: в центре точки видны полностью, к краям плавно тают.
        .mask {
            EllipticalGradient(
                stops: [
                    .init(color: .black, location: 0),
                    .init(color: .black, location: Self.fadeStart),
                    .init(color: .clear, location: 1)
                ],
                center: .center,
                startRadiusFraction: 0,
                endRadiusFraction: 0.5
            )
        }
        .accessibilityElement()
        .accessibilityLabel(seed)
    }

    private func draw(in context: inout GraphicsContext) {
        let idle = GraphicsContext.Shading.color(Self.idleColor)
        for index in 0..<life.cellCount {
            let center = life.position(of: index)
            let glow = life.glow[index]

            // Пустая клетка — такая же серая точка, как в поле теста.
            if glow < 0.98 {
                context.fill(Self.dot(at: center, diameter: Self.idleDiameter), with: idle)
            }
            guard glow > 0.02 else { continue }

            let diameter = Self.idleDiameter + (Self.liveDiameter - Self.idleDiameter) * glow
            context.fill(
                Self.dot(at: center, diameter: diameter),
                with: .color(Color.startAccent.opacity(Double(glow)))
            )
        }
    }

    private static func dot(at center: CGPoint, diameter: CGFloat) -> Path {
        Path(ellipseIn: CGRect(
            x: center.x - diameter / 2,
            y: center.y - diameter / 2,
            width: diameter,
            height: diameter
        ))
    }

    private static let idleColor = Color(red: 173 / 255, green: 173 / 255, blue: 173 / 255).opacity(0.6)
    private static let idleDiameter: CGFloat = 3.8
    private static let liveDiameter: CGFloat = 9
    /// Доля радиуса, после которой поле начинает растворяться.
    private static let fadeStart: CGFloat = 0.45
}

// MARK: - Simulation

/// Состояние «Жизни». Обычный класс без наблюдения: его шагает `TimelineView`,
/// как и `DotFieldSimulation` в тестах.
final class LifeSimulation {
    static let spacing: CGFloat = 14
    /// Сколько надпись висит неподвижно, прежде чем ожить.
    private static let seedHold: TimeInterval = 1.6
    /// Длительность одного поколения.
    private static let tick: TimeInterval = 0.14
    /// После стольких поколений надпись появляется заново, даже если жизнь не утихла.
    private static let maxGenerations = 400

    var isFrozen = false

    private(set) var cols = 0
    private(set) var rows = 0
    /// Яркость каждой клетки 0…1: плавно догоняет «жива / мертва».
    private(set) var glow: [CGFloat] = []

    private var cells: [Bool] = []
    private var recent: [[Bool]] = []
    private var origin: CGPoint = .zero
    private var size: CGSize = .zero
    private var seed = ""
    private var generation = 0
    private var holdUntil: Date?
    private var lastTick: Date?
    private var lastFrame: Date?

    var cellCount: Int { cols * rows }

    func configure(size: CGSize, seed: String) {
        guard size.width > 0, size.height > 0, size != self.size || seed != self.seed else { return }
        self.size = size
        self.seed = seed
        cols = max(Int(size.width / Self.spacing), 1)
        rows = max(Int(size.height / Self.spacing), 1)
        origin = CGPoint(
            x: (size.width - CGFloat(cols - 1) * Self.spacing) / 2,
            y: (size.height - CGFloat(rows - 1) * Self.spacing) / 2
        )
        glow = Array(repeating: 0, count: cellCount)
        reseed()
    }

    func position(of index: Int) -> CGPoint {
        CGPoint(
            x: origin.x + CGFloat(index % cols) * Self.spacing,
            y: origin.y + CGFloat(index / cols) * Self.spacing
        )
    }

    func step(to date: Date) {
        defer { lastFrame = date }
        guard cellCount > 0 else { return }

        // Плавное разгорание и затухание точек, независимо от темпа поколений.
        let elapsed = lastFrame.map { min(CGFloat(date.timeIntervalSince($0)), 1 / 30) } ?? 0
        let follow = min(elapsed * 12, 1)
        for index in glow.indices {
            let target: CGFloat = cells[index] ? 1 : 0
            glow[index] += (target - glow[index]) * follow
        }

        guard !isFrozen else { return }
        if holdUntil == nil { holdUntil = date.addingTimeInterval(Self.seedHold) }
        guard let holdUntil, date >= holdUntil else { return }
        if let lastTick, date.timeIntervalSince(lastTick) < Self.tick { return }
        lastTick = date
        advance()
    }

    /// Подбрасывает глайдер в точку касания и сразу запускает жизнь.
    func spawnGlider(at location: CGPoint) {
        guard cellCount > 0 else { return }
        let col = Int(((location.x - origin.x) / Self.spacing).rounded())
        let row = Int(((location.y - origin.y) / Self.spacing).rounded())
        let flipX = Bool.random()
        let flipY = Bool.random()
        for (dx, dy) in Self.glider {
            let x = flipX ? -dx : dx
            let y = flipY ? -dy : dy
            cells[index(col: col + x, row: row + y)] = true
        }
        recent.removeAll()
        holdUntil = .distantPast
    }

    // MARK: Rules

    private func advance() {
        var next = [Bool](repeating: false, count: cellCount)
        for row in 0..<rows {
            for col in 0..<cols {
                var neighbours = 0
                for dy in -1...1 {
                    for dx in -1...1 where dx != 0 || dy != 0 {
                        if cells[index(col: col + dx, row: row + dy)] { neighbours += 1 }
                    }
                }
                let i = row * cols + col
                next[i] = neighbours == 3 || (cells[i] && neighbours == 2)
            }
        }

        generation += 1
        // Вымерли, застыли или зациклились — показываем надпись снова.
        if !next.contains(true) || next == cells || recent.contains(next) || generation > Self.maxGenerations {
            reseed()
            return
        }
        recent.append(next)
        if recent.count > 12 { recent.removeFirst() }
        cells = next
    }

    /// Поле замкнуто в тор: края переходят друг в друга.
    private func index(col: Int, row: Int) -> Int {
        let c = ((col % cols) + cols) % cols
        let r = ((row % rows) + rows) % rows
        return r * cols + c
    }

    private func reseed() {
        cells = Array(repeating: false, count: cellCount)
        recent.removeAll()
        generation = 0
        holdUntil = nil
        lastTick = nil

        let glyphs = seed.uppercased().compactMap { Self.font[$0] }
        guard !glyphs.isEmpty else { return }

        // Ширина надписи: по 3 клетки на знак и по 1 между знаками.
        let baseWidth = glyphs.count * 4 - 1
        let scale = (baseWidth * 2 <= cols - 2 && 10 <= rows - 2) ? 2 : 1
        let width = baseWidth * scale
        let height = 5 * scale
        let left = (cols - width) / 2
        let top = max((rows - height) / 2, 0)

        for (n, glyph) in glyphs.enumerated() {
            for (y, line) in glyph.enumerated() {
                for (x, mark) in line.enumerated() where mark == "#" {
                    for sy in 0..<scale {
                        for sx in 0..<scale {
                            let col = left + (n * 4 + x) * scale + sx
                            let row = top + y * scale + sy
                            guard col >= 0, col < cols, row < rows else { continue }
                            cells[row * cols + col] = true
                        }
                    }
                }
            }
        }
    }

    private static let glider: [(Int, Int)] = [(0, -1), (1, 0), (-1, 1), (0, 1), (1, 1)]

    /// Пиксельный шрифт 3×5 для надписей на поле.
    private static let font: [Character: [String]] = [
        "0": ["###", "#.#", "#.#", "#.#", "###"],
        "1": [".#.", "##.", ".#.", ".#.", "###"],
        "2": ["###", "..#", "###", "#..", "###"],
        "3": ["###", "..#", "###", "..#", "###"],
        "4": ["#.#", "#.#", "###", "..#", "..#"],
        "5": ["###", "#..", "###", "..#", "###"],
        "6": ["###", "#..", "###", "#.#", "###"],
        "7": ["###", "..#", ".#.", ".#.", ".#."],
        "8": ["###", "#.#", "###", "#.#", "###"],
        "9": ["###", "#.#", "###", "..#", "###"],
        "O": ["###", "#.#", "#.#", "#.#", "###"],
        "F": ["###", "#..", "##.", "#..", "#.."],
        "N": ["#.#", "###", "###", "#.#", "#.#"],
        "A": [".#.", "#.#", "###", "#.#", "#.#"]
    ]
}
