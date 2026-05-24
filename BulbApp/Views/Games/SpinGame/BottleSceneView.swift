//
//  BottleSceneView.swift
//  BulbApp
//

import SwiftUI
import RealityKit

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

    func spin(deltaAngle: Float, duration: TimeInterval) {
        guard let bottle else { return }
        currentAngle += deltaAngle

        var target = bottle.transform
        let spin = simd_quatf(angle: currentAngle, axis: [0, 0, 1])
        target.rotation = spin * layFlatRotation

        bottle.move(
            to: target,
            relativeTo: bottle.parent,
            duration: duration,
            timingFunction: .easeOut
        )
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
