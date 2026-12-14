//
//  GooeyCirclesLayer.swift
//  BulbApp
//

import SwiftUI

/// Прямоугольник, к которому «прилипают» круги: шапка, таймер и т. п.
struct GooeyAnchor: Equatable {
    var rect: CGRect
    var cornerRadius: CGFloat
}

/// Круги под пальцами с эффектом слияния (metaballs): всё рисуется одним слоем,
/// размывается и обрезается по порогу альфы — соседние фигуры срастаются.
/// Якоря рисуются тем же цветом, что и реальные шапка/кнопка поверх,
/// поэтому круги визуально перетекают в них.
struct GooeyCirclesLayer: View {
    let circles: [GameCircle]
    let anchors: [GooeyAnchor]
    let color: Color

    var circleDiameter: CGFloat = 101
    var winnerDiameter: CGFloat = 170

    /// Чем больше размытие, тем раньше и мягче круги тянутся друг к другу.
    private let blurRadius: CGFloat = 12
    private let appearDuration: TimeInterval = 0.25
    private let winDuration: TimeInterval = 0.5

    var body: some View {
        TimelineView(.animation(paused: circles.isEmpty)) { timeline in
            Canvas { context, _ in
                let now = timeline.date

                context.addFilter(.alphaThreshold(min: 0.5, color: color))
                context.addFilter(.blur(radius: blurRadius))

                context.drawLayer { layer in
                    for anchor in anchors {
                        layer.fill(
                            Path(roundedRect: anchor.rect, cornerRadius: anchor.cornerRadius),
                            with: .color(.black)
                        )
                    }

                    for circle in circles {
                        let diameter = diameter(for: circle, at: now)
                        let rect = CGRect(
                            x: circle.position.x - diameter / 2,
                            y: circle.position.y - diameter / 2,
                            width: diameter,
                            height: diameter
                        )
                        layer.fill(Path(ellipseIn: rect), with: .color(.black))
                    }
                }
            }
        }
        .allowsHitTesting(false)
    }

    private func diameter(for circle: GameCircle, at date: Date) -> CGFloat {
        if let wonAt = circle.wonAt {
            let progress = min(1, date.timeIntervalSince(wonAt) / winDuration)
            return circleDiameter + (winnerDiameter - circleDiameter) * easeOutBack(progress)
        }

        let progress = min(1, date.timeIntervalSince(circle.createdAt) / appearDuration)
        return circleDiameter * easeOutBack(progress)
    }

    /// Лёгкий «перелёт» в конце, как у пружины.
    private func easeOutBack(_ t: Double) -> CGFloat {
        let c1 = 1.70158
        let c3 = c1 + 1
        let x = t - 1
        return CGFloat(1 + c3 * x * x * x + c1 * x * x)
    }
}
