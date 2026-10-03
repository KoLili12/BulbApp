//
//  BottleSceneView.swift
//  BulbApp
//

import SwiftUI
import RealityKit
import QuartzCore

@MainActor
final class BottleController {
    var bottle: Entity?
    var currentAngle: Float = 0
    let layFlatRotation = simd_quatf(angle: .pi / 2, axis: [0, 1, 0])

    func applyRotation() {
        guard let bottle else { return }
        let spin = simd_quatf(angle: currentAngle, axis: [0, 0, 1])
        bottle.transform.rotation = spin * layFlatRotation
    }

    private var spinTask: Task<Void, Never>?

    /// Крутит бутылку на `deltaAngle` радиан с замедлением к концу.
    /// Угол обновляется покадрово: `move(to:)` интерполирует кватернион
    /// по кратчайшей дуге, и полные обороты при нём теряются.
    func spin(deltaAngle: Float, duration: TimeInterval) {
        spinTask?.cancel()

        let startAngle = currentAngle
        let startTime = CACurrentMediaTime()

        spinTask = Task { [weak self] in
            while !Task.isCancelled {
                guard let self else { return }
                let progress = min((CACurrentMediaTime() - startTime) / duration, 1)
                // easeOutCubic: стартует быстро и плавно останавливается.
                let eased = 1 - pow(1 - progress, 3)
                currentAngle = startAngle + deltaAngle * Float(eased)
                applyRotation()

                if progress >= 1 { return }
                try? await Task.sleep(for: .milliseconds(8))
            }
        }
    }
}

struct BottleSceneView: View {
    let controller: BottleController

    var body: some View {
        RealityView { content in
            do {
                let bottle = try await Entity(named: "optimized_bottle")
                bottle.name = "bottle"
                bottle.scale = SIMD3(repeating: 0.37)
                controller.bottle = bottle
                controller.applyRotation()
                content.add(bottle)
            } catch {
                let fallback = ModelEntity(
                    mesh: .generateCylinder(height: 0.25, radius: 0.04),
                    materials: [SimpleMaterial(color: .green, isMetallic: false)]
                )
                fallback.name = "bottle"
                fallback.scale = SIMD3(repeating: 0.37)
                controller.bottle = fallback
                controller.applyRotation()
                content.add(fallback)
            }
        }
    }
}

#Preview {
    BottleSceneView(controller: BottleController())
        .background(Color(red: 0.4, green: 0.2, blue: 0.9))
}
