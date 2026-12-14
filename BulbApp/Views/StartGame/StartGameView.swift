//
//  StartGameView.swift
//  BulbApp
//

import SwiftUI

/// Экран настройки игры «Choose mode». По «start» бэкенд собирает колоду
/// под выбранные настройки (`POST /tod/sessions`), и открывается игра.
struct StartGameView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var presentedGame: PresentedGame?
    /// В макете обе строки не выбраны — пока не выбрать хотя бы одну, start недоступен.
    @State private var selectedTypes: Set<CardType> = []
    @State private var selectedSafety: SafetyMode = .safe
    @State private var selectedMode: SelectedSpinTouch = .touch
    @State private var isStarting = false
    @State private var errorMessage: String?

    let service: TruthOrDareService

    init(service: TruthOrDareService) {
        self.service = service
    }

    @State private var atTop = true

    var body: some View {
        NavigationStack {
            root
                .toolbar(.hidden, for: .navigationBar)
        }
        .interactiveCover(enabled: !isStarting && presentedGame == nil, atTop: atTop)
    }

    private var root: some View {
        GeometryReader { proxy in
            ScrollView {
                content
                    .frame(minHeight: proxy.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
            .onScrollGeometryChange(for: Bool.self) { geometry in
                geometry.contentOffset.y <= -geometry.contentInsets.top + 1
            } action: { _, top in
                atTop = top
            }
            .scrollIndicators(.hidden)
        }
        .background(Color.backMain.ignoresSafeArea())
        // Режим и колоду передаём через item: замыкание с isPresented читало бы
        // устаревшие значения, т.к. body от них не зависит.
        .navigationDestination(item: $presentedGame) { game in
            Group {
                switch game.mode {
                case .spin:
                    SpinGameView(deck: game.deck)
                case .touch:
                    TouchGameView(deck: game.deck)
                }
            }
            .navigationBarBackButtonHidden()
            .toolbar(.hidden, for: .navigationBar)
        }
        .alert(
            "Can't start the game",
            isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            ),
            presenting: errorMessage
        ) { _ in
            Button("OK", role: .cancel) { errorMessage = nil }
        } message: { message in
            Text(message)
        }
    }

    private func startGame() async {
        guard canStart else { return }
        isStarting = true
        defer { isStarting = false }

        do {
            // Обе строки — смешанная колода (бэкенд ждёт `type: null`), одна — только её тип.
            let batch = try await service.startSession(
                type: selectedTypes.count == 1 ? selectedTypes.first : nil,
                intensities: selectedSafety.intensities
            )
            guard !batch.cards.isEmpty else {
                if let sessionID = batch.sessionId {
                    try? await service.endSession(sessionID: sessionID)
                }
                errorMessage = "There are no cards for these settings yet. Try other ones or add your own in Profile → My cards."
                return
            }
            presentedGame = PresentedGame(
                mode: selectedMode,
                deck: ChallengeDeck(batch: batch, service: service)
            )
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private var content: some View {
        VStack(spacing: 0) {
            header
                .padding(.top, 13)

            ExampleCardsView()
                .padding(.top, 49)

            Spacer(minLength: 32)

            SafetyModeView(selection: $selectedSafety)

            TruthDareView(selectedTypes: $selectedTypes)
                .padding(.top, 23)

            TouchSpinView(selectedOption: $selectedMode)
                .padding(.top, 18)

            startButton
                .padding(.top, 22)
                .padding(.bottom, 4)
        }
        .padding(.horizontal, 30)
    }

    private var header: some View {
        Text("Choose mode")
            .figmaSFPro(size: 20, weight: .semibold)
            .foregroundStyle(Color.text)
            // В макете заголовок стоит на 50% − 65.5pt, это на ⅓pt правее центра.
            .offset(x: 0.33)
            .frame(maxWidth: .infinity)
            .overlay(alignment: .trailing) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(Color.text.opacity(0.7))
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                // Глиф крестика в макете: x 344.7…360, y 76…91.3.
                .offset(x: 11.5, y: -0.33)
            }
    }

    private var startButton: some View {
        Button {
            Task { await startGame() }
        } label: {
            ZStack {
                Text("start")
                    .font(.custom("Arial", size: 19).weight(.bold))
                    .opacity(isStarting ? 0 : 1)
                if isStarting {
                    ProgressView()
                        .tint(.white)
                }
            }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(
                    Capsule()
                        .fill(Color.startAccent)
                        .shadow(color: .black.opacity(0.15), radius: 7.5, x: 0, y: 4)
                        .glossyInnerShadows(Capsule(), depth: 4)
                )
        }
        .buttonStyle(.plain)
        .disabled(!canStart)
        .opacity(canStart || isStarting ? 1 : 0.5)
        .animation(.easeInOut(duration: 0.2), value: canStart)
    }

    private var canStart: Bool {
        !selectedTypes.isEmpty && !isStarting
    }
}

/// Открытая игра: режим и её колода.
private struct PresentedGame: Hashable {
    let id = UUID()
    let mode: SelectedSpinTouch
    let deck: ChallengeDeck

    static func == (lhs: Self, rhs: Self) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

/// Пример подборки над настройками. Пока фиксированный.
// TODO: Подставлять реальную подборку, когда появится API.
private struct ExampleCardsView: View {
    private let cornerRadius: CGFloat = 32
    private let cardFill = Color(lightHex: "FAFFF2", darkHex: "1B1E17")

    var body: some View {
        card(
            text: "Why are pyramids that shape — is it to stop homeless people sleeping on them?",
            fontSize: 18,
            border: Color(light: .black.opacity(0.6), dark: .white.opacity(0.3))
        ) {
            ZStack {
                InnerShadowLayer(shape: shape, color: Color(red: 171 / 255, green: 215 / 255, blue: 60 / 255), blur: 4)
                InnerShadowLayer(shape: shape, color: Color(red: 171 / 255, green: 215 / 255, blue: 60 / 255).opacity(0.4), blur: 37.5)
            }
        }
        // Вторая карточка колоды выглядывает из-под первой.
        .background(alignment: .top) {
            card(
                text: "Dance the Trump dance without music for 30 seconds and then imitate his manner of speaking in the next round.",
                fontSize: 17,
                border: .startAccent.opacity(0.8),
                // Размеры из макета: 317 × 106, на 2pt ниже верхней карточки.
                height: 106,
                glowOnTop: true
            ) {
                InnerShadowLayer(shape: shape, color: .startAccent.opacity(0.4), blur: 37.5)
            }
            .padding(.horizontal, 8)
            .padding(.top, 2)
        }
        .allowsHitTesting(false)
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: cornerRadius)
    }

    private func card<Glow: View>(
        text: String,
        fontSize: CGFloat,
        border: Color,
        height: CGFloat? = nil,
        glowOnTop: Bool = false,
        @ViewBuilder glow: () -> Glow
    ) -> some View {
        Text(text)
            .figmaSFPro(size: fontSize, weight: .medium)
            // Шаг строк в макете — 21pt, у системного SF Pro он ~21.5.
            .lineHeight(.exact(points: 21))
            .foregroundStyle(Color.text)
            .opacity(0.9)
            .frame(maxWidth: .infinity, maxHeight: height == nil ? nil : .infinity, alignment: .topLeading)
            // Текстовый блок в макете 292pt при карточке 333pt: справа отступ 21.
            // При точной высоте строки iOS отдаёт лишний 1pt сверху — компенсируем.
            .padding(.leading, 20)
            .padding(.trailing, 21)
            .padding(.top, 19)
            .padding(.bottom, 21)
            .frame(height: height)
            .background(
                // В Figma внутренние тени ложатся поверх обводки — поэтому
                // она не чёрная, а с зелёным/фиолетовым отливом.
                // Порядок свечения и «объёма» у карточек в макете разный.
                shape
                    .fill(cardFill)
                    .overlay(shape.strokeBorder(border, lineWidth: 2))
                    .shadow(color: .black.opacity(0.15), radius: 7.5, x: 0, y: 4)
                    .overlay { if !glowOnTop { glow() } }
                    .glossyInnerShadows(shape, depth: 4)
                    .overlay { if glowOnTop { glow() } }
            )
    }
}

/// Какие карточки брать в игру. Интенсивность карточкам выставляет модерация.
enum SafetyMode {
    /// Только безопасные.
    case safe
    /// Все одобренные: и безопасные, и откровенные.
    case wild

    var intensities: [CardIntensity] {
        switch self {
        case .safe: [.safe]
        case .wild: [.safe, .wild]
        }
    }
}

/// Safe / Wild.
private struct SafetyModeView: View {
    @Binding var selection: SafetyMode

    var body: some View {
        HStack(spacing: 13) {
            pill("Safe", mode: .safe)
            pill("Wild", mode: .wild)
        }
    }

    private func pill(_ title: String, mode: SafetyMode) -> some View {
        let isSelected = selection == mode

        return Button {
            selection = mode
        } label: {
            Text(title)
                .figmaSFPro(size: 18, weight: .medium)
                .foregroundStyle(Color.text)
                .padding(.top, 19)
                .frame(maxWidth: .infinity)
                .frame(height: 60, alignment: .top)
                .background(
                    // Выбранная опция в макете: заливка #EFEFEF и мягкое свечение.
                    StartOptionBackground(
                        shape: RoundedRectangle(cornerRadius: 32),
                        fill: isSelected
                            ? Color.surfaceSelected
                            : .backgroundButCateg,
                        glow: isSelected ? .soft : nil
                    )
                )
                .contentShape(RoundedRectangle(cornerRadius: 32))
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    StartGameView(service: MockTruthOrDareService())
}
