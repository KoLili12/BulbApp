import SwiftUI

extension View {
    /// Перетаскиваем весь fullScreenCover, включая фон NavigationStack.
    func interactiveCover(enabled: Bool = true, edgeBack: Bool = true, atTop: Bool = true) -> some View {
        modifier(InteractiveCover(enabled: enabled, edgeBack: edgeBack, atTop: atTop))
            .presentationBackground(.clear)
    }

    func interactiveOverlay(onClose: @escaping () -> Void) -> some View {
        modifier(InteractiveCover(enabled: true, edgeBack: true, atTop: true, onClose: onClose))
    }
}

private struct InteractiveCover: ViewModifier {
    @Environment(\.dismiss) private var dismiss
    let enabled: Bool
    let edgeBack: Bool
    let atTop: Bool
    var onClose: (() -> Void)?

    private enum Direction { case right, down, ignored }
    @State private var direction: Direction?
    @State private var offset = CGSize.zero
    @State private var size = CGSize.zero
    @State private var finishing = false
    @GestureState private var dragging = false

    func body(content: Content) -> some View {
        content
            .onGeometryChange(for: CGSize.self) { proxy in
                CGSize(width: proxy.size.width,
                       height: proxy.size.height + proxy.safeAreaInsets.top + proxy.safeAreaInsets.bottom)
            } action: { size = $0 }
            .offset(offset)
            .contentShape(Rectangle())
            .simultaneousGesture(drag, isEnabled: enabled && !finishing)
            .onChange(of: dragging) {
                // Система может отменить касание без вызова onEnded.
                if !dragging && !finishing { reset() }
            }
    }

    private var drag: some Gesture {
        DragGesture(minimumDistance: 10)
            .updating($dragging) { _, active, _ in active = true }
            .onChanged { value in
                let distance = value.translation
                if direction == nil {
                    if edgeBack, value.startLocation.x <= 28, distance.width > abs(distance.height) * 1.5 {
                        direction = .right
                    } else if atTop, value.startLocation.y <= 56, distance.height > abs(distance.width) * 1.5 {
                        direction = .down
                    } else {
                        direction = .ignored
                    }
                }
                switch direction {
                case .right: offset.width = max(0, distance.width)
                case .down: offset.height = max(0, distance.height)
                default: break
                }
            }
            .onEnded { value in
                guard direction == .right || direction == .down else {
                    reset()
                    return
                }
                let horizontal = direction == .right
                let length = horizontal ? size.width : size.height
                let distance = horizontal ? value.translation.width : value.translation.height
                let velocity = horizontal ? value.velocity.width : value.velocity.height
                guard enabled, length > 0, distance > 48, velocity > -180,
                      distance > min(150, length * 0.33) || velocity > 650 else {
                    reset()
                    return
                }

                finishing = true
                withAnimation(.easeOut(duration: 0.22), completionCriteria: .removed) {
                    offset = horizontal ? CGSize(width: length, height: 0) : CGSize(width: 0, height: length)
                } completion: {
                    var transaction = Transaction()
                    transaction.disablesAnimations = true
                    withTransaction(transaction) {
                        if let onClose { onClose() } else { dismiss() }
                    }
                }
            }
    }

    private func reset() {
        direction = nil
        withAnimation(.spring(duration: 0.3, bounce: 0.08)) { offset = .zero }
    }
}

// Скрытая системная панель отключает штатный жест возврата.
// Включаем его только у видимого экрана и возвращаем делегат при уходе.
struct InteractiveBack: UIViewControllerRepresentable {
    var enabled = true

    func makeUIViewController(context: Context) -> Controller { Controller() }

    func updateUIViewController(_ controller: Controller, context: Context) {
        controller.enabled = enabled
    }

    final class Controller: UIViewController, UIGestureRecognizerDelegate {
        var enabled = true
        private weak var originalDelegate: UIGestureRecognizerDelegate?
        private weak var gesture: UIGestureRecognizer?
        private var wasEnabled = false

        override func viewDidAppear(_ animated: Bool) {
            super.viewDidAppear(animated)
            guard let recognizer = navigationController?.interactiveContentPopGestureRecognizer,
                  recognizer.delegate !== self else { return }
            gesture = recognizer
            originalDelegate = recognizer.delegate
            wasEnabled = recognizer.isEnabled
            recognizer.delegate = self
            recognizer.isEnabled = true
        }

        override func viewWillDisappear(_ animated: Bool) {
            super.viewWillDisappear(animated)
            guard let gesture, gesture.delegate === self else { return }
            gesture.delegate = originalDelegate
            if gesture.state == .possible { gesture.isEnabled = wasEnabled }
        }

        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
            touch.location(in: gestureRecognizer.view).x <= 28
        }

        func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
            guard enabled, let nav = navigationController, nav.viewControllers.count > 1,
                  nav.transitionCoordinator == nil,
                  let pan = gestureRecognizer as? UIPanGestureRecognizer else { return false }
            let velocity = pan.velocity(in: nav.view)
            return velocity.x > abs(velocity.y) * 1.5
        }
    }
}
