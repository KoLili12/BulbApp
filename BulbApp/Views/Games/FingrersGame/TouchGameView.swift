//
//  TouchGameView.swift
//  BulbApp
//
//  Created by Николай Жирнов on 19.12.2025.
//

import SwiftUI
import Combine

// MARK: - Main View

struct TouchGameView: View {
    @StateObject private var gameState = GameState()
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            // Фиолетовый фон
            Color(red: 0.4, green: 0.2, blue: 0.9)
                .ignoresSafeArea()

            // Круги для пальцев
            ForEach(gameState.circles) { circle in
                CircleView(
                    circle: circle,
                    isWinner: gameState.winnerId == circle.id,
                )
                .animation(.easeInOut, value: circle.position)
                .position(circle.position)
            }
            
            
            // Обратный отсчёт
            if gameState.countdown > 0 {
                Text("\(gameState.countdown)")
                    .font(.system(size: 80, weight: .bold))
                    .foregroundColor(.white.opacity(0.5))
            }
            
            GeometryReader { geo in
                // Multitouch обработчик
                MultitouchView(
                    gameState: gameState,
                    safeAreaTop: geo.safeAreaInsets.top
                )
                .frame(width: geo.size.width, height: geo.size.height)
            }
            
            VStack {
                TopChallengesCardView(
                    onExit: {
                        dismiss()
                    },
                    challengeType: .dare,
                    challenges: [
                        "Dance the Trump dance without music for 30 seconds and then imitate his manner of speaking in the next round.",
                        "Do 10 push-ups right now!",
                        "Speak in a British accent for the next 3 rounds.",
                        "Let the group pick a song and you must dance to it.",
                        "Call a friend and sing Happy Birthday to them.",
                        "Dance the Trump dance without music for 30 seconds and then imitate his manner of speaking in the next round.",
                        "Do 10 push-ups right now!",
                        "Speak in a British accent for the next 3 rounds.",
                        "Let the group pick a song and you must dance to it.",
                        "Call a friend and sing Happy Birthday to them."
                    ]
                )
                .padding()
                Spacer()
            }
        }
    }
}


// MARK: - Game State

class GameState: ObservableObject {
    @Published var circles: [GameCircle] = []
    @Published var countdown: Int = 0
    @Published var winnerId: UUID?
    
    private var countdownTimer: Timer?
    private let feedbackGenerator = UIImpactFeedbackGenerator(style: .medium)
    private let heavyGenerator = UIImpactFeedbackGenerator(style: .heavy)
    
    private let minimumPlayers = 2
    private let holdDuration: TimeInterval = 1.5 // Время удержания перед отсчётом
    
    private var holdTimer: Timer?
    private var pulseTimer: Timer?
    
    init() {
        feedbackGenerator.prepare()
        heavyGenerator.prepare()
    }
    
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
        
        // Если игра ещё не завершена — сбрасываем отсчёт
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
    
    private func checkAllPressed() {
        let allPressed = circles.allSatisfy { $0.isPressed }
        
        if allPressed && countdown == 0 && winnerId == nil {
            startCountdown()
        } else if !allPressed && countdown > 0 {
            cancelCountdown()
        }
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
        
        // Выбираем случайного победителя
        let winnerIndex = Int.random(in: 0..<circles.count)
        circles[winnerIndex].isPressed = true
        
        let notification = UINotificationFeedbackGenerator()
        notification.notificationOccurred(.success)
    }
}

// MARK: - Game Circle Model

struct GameCircle: Identifiable {
    let id = UUID()
    let touchId: ObjectIdentifier
    var position: CGPoint
    var isPressed: Bool = false
}

// MARK: - Multitouch UIViewRepresentable

struct MultitouchView: UIViewRepresentable {
    let gameState: GameState
    let safeAreaTop: CGFloat
    
    func makeUIView(context: Context) -> MultitouchUIView {
        let view = MultitouchUIView()
        view.gameState = gameState
        view.safeAreaTop = safeAreaTop
        view.isMultipleTouchEnabled = true
        view.backgroundColor = .clear
        return view
    }
    
    func updateUIView(_ uiView: MultitouchUIView, context: Context) {
        uiView.gameState = gameState
    }
}

class MultitouchUIView: UIView {
    var gameState: GameState?
    var safeAreaTop: CGFloat = 0
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            guard let view = self.window else { return }
            
            var point = touch.location(in: view)
            point.y -= safeAreaTop
            let touchId = ObjectIdentifier(touch)
            
            if !view.bounds.contains(point) {
                gameState?.touchEnded(id: touchId)
                continue
            }
            gameState?.touchBegan(id: touchId, at: point)
        }
    }
    
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            guard let view = self.window else { return }
            
            var point = touch.location(in: view)
            point.y -= safeAreaTop
            let touchId = ObjectIdentifier(touch)
            
            if !view.bounds.contains(point) {
                gameState?.touchEnded(id: touchId)
                continue
            }
        
            gameState?.touchMoved(id: touchId, to: point)
        }
    }
    
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            let touchId = ObjectIdentifier(touch)
            gameState?.touchEnded(id: touchId)
        }
    }
    
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        touchesEnded(touches, with: event)
    }
}

// MARK: - Preview

#Preview {
    TouchGameView()
}
