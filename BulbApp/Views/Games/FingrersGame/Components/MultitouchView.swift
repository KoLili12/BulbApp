//
//  MultitouchView.swift
//  BulbApp
//
//  Created by Николай Жирнов on 19.12.2025.
//

import SwiftUI

struct MultitouchView: UIViewRepresentable {
    let viewModel: TouchGameViewModel
    let safeAreaTop: CGFloat

    func makeUIView(context: Context) -> MultitouchUIView {
        let view = MultitouchUIView()
        view.viewModel = viewModel
        view.safeAreaTop = safeAreaTop
        view.isMultipleTouchEnabled = true
        view.backgroundColor = .clear
        return view
    }

    func updateUIView(_ uiView: MultitouchUIView, context: Context) {
        uiView.viewModel = viewModel
    }
}

final class MultitouchUIView: UIView {
    var viewModel: TouchGameViewModel?
    var safeAreaTop: CGFloat = 0

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            guard let view = self.window else { return }

            var point = touch.location(in: view)
            point.y -= safeAreaTop
            let touchId = ObjectIdentifier(touch)

            if !view.bounds.contains(point) {
                viewModel?.touchEnded(id: touchId)
                continue
            }
            viewModel?.touchBegan(id: touchId, at: point)
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            guard let view = self.window else { return }

            var point = touch.location(in: view)
            point.y -= safeAreaTop
            let touchId = ObjectIdentifier(touch)

            if !view.bounds.contains(point) {
                viewModel?.touchEnded(id: touchId)
                continue
            }

            viewModel?.touchMoved(id: touchId, to: point)
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            let touchId = ObjectIdentifier(touch)
            viewModel?.touchEnded(id: touchId)
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        touchesEnded(touches, with: event)
    }
}
