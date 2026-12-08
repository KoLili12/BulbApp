//
//  OrientationLock.swift
//  BulbApp
//

import SwiftUI
import UIKit

/// Разрешённые ориентации окна. По умолчанию — как в настройках проекта;
/// экран, которому нужна своя ориентация (игра на ассоциации — только горизонтально),
/// ставит её на время показа модификатором `.orientationLock(_:)`.
final class OrientationLock {
    static let shared = OrientationLock()

    static let defaultMask: UIInterfaceOrientationMask = .allButUpsideDown

    var mask: UIInterfaceOrientationMask = OrientationLock.defaultMask

    /// Меняет разрешённые ориентации и просит систему повернуть окно.
    func set(_ newMask: UIInterfaceOrientationMask, rotateTo preferred: UIInterfaceOrientationMask? = nil) {
        mask = newMask
        guard let scene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first(where: { $0.activationState == .foregroundActive }) ?? UIApplication.shared.connectedScenes.first as? UIWindowScene
        else { return }
        scene.keyWindow?.rootViewController?.setNeedsUpdateOfSupportedInterfaceOrientations()
        scene.requestGeometryUpdate(.iOS(interfaceOrientations: preferred ?? newMask)) { _ in }
    }
}

/// Делегат приложения нужен только для того, чтобы отдавать системе текущую маску ориентаций.
final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        supportedInterfaceOrientationsFor window: UIWindow?
    ) -> UIInterfaceOrientationMask {
        OrientationLock.shared.mask
    }
}

private struct OrientationLockModifier: ViewModifier {
    let mask: UIInterfaceOrientationMask

    func body(content: Content) -> some View {
        content
            .onAppear { OrientationLock.shared.set(mask) }
            .onDisappear { OrientationLock.shared.set(OrientationLock.defaultMask, rotateTo: .portrait) }
    }
}

extension View {
    /// Пока экран показан, окно поворачивается только в разрешённые ориентации;
    /// при закрытии возвращается книжная ориентация.
    func orientationLock(_ mask: UIInterfaceOrientationMask) -> some View {
        modifier(OrientationLockModifier(mask: mask))
    }
}
