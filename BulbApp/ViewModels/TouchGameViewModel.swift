//
//  TouchGameViewModel.swift
//  BulbApp
//
//  Created by Николай Жирнов on 19.12.2025.
//

import Combine
import SwiftUI

final class TouchGameViewModel: ObservableObject {
    @Published var circles: [GameCircle] = []
    @Published var countdown: Int = 0
    @Published var winnerId: UUID?

    private var countdownTimer: Timer?
    private var holdTimer: Timer?
    private var pulseTimer: Timer?

    private let feedbackGenerator = UIImpactFeedbackGenerator(style: .medium)
    private let heavyGenerator = UIImpactFeedbackGenerator(style: .heavy)

    private let minimumPlayers = 2
    private let holdDuration: TimeInterval = 1.5

    init() {
        feedbackGenerator.prepare()
        heavyGenerator.prepare()
    }

    // MARK: - Touch Input

    func touchBegan(id: ObjectIdentifier, at point: CGPoint) {
        let circle = GameCircle(touchId: id, position: point)
        circles.append(circle)

        feedbackGenerator.impactOccurred(intensity: 0.5)

        checkStartCondition()
    }

    func touchMoved(id: ObjectIdentifier, to point: CGPoint) {
        guard let index = circles.firstIndex(where: { $0.touchId == id }) else { return }
        circles[index].position = point
    }

    func touchEnded(id: ObjectIdentifier) {
        circles.removeAll { $0.touchId == id }

        // Все отпустили палец — раунд закончен, можно играть заново.
        if circles.isEmpty {
            winnerId = nil
        }

        if winnerId == nil {
            cancelCountdown()
            cancelHoldTimer()
        }

        checkStartCondition()
    }

    // MARK: - Game Logic

    private func checkStartCondition() {
        if circles.count >= minimumPlayers && winnerId == nil && countdown == 0 {
            startHoldTimer()
        } else if circles.count < minimumPlayers {
            cancelHoldTimer()
            cancelCountdown()
        }
    }

    private func startHoldTimer() {
        cancelHoldTimer()

        holdTimer = Timer.scheduledTimer(withTimeInterval: holdDuration, repeats: false) { [weak self] _ in
            self?.startCountdown()
        }
    }

    private func cancelHoldTimer() {
        holdTimer?.invalidate()
        holdTimer = nil
    }

    private func startCountdown() {
        countdown = 3
        feedbackGenerator.impactOccurred()

        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }

            self.countdown -= 1
            self.feedbackGenerator.impactOccurred()

            if self.countdown == 0 {
                self.selectWinner()
            }
        }
    }

    private func cancelCountdown() {
        countdownTimer?.invalidate()
        countdownTimer = nil
        countdown = 0
    }

    private func selectWinner() {
        countdownTimer?.invalidate()
        countdownTimer = nil

        let winnerIndex = Int.random(in: 0..<circles.count)
        circles[winnerIndex].isPressed = true
        circles[winnerIndex].wonAt = Date()
        winnerId = circles[winnerIndex].id

        let notification = UINotificationFeedbackGenerator()
        notification.notificationOccurred(.success)
    }
}
