//
//  StartGameView.swift
//  BulbApp
//

import SwiftUI

struct StartGameView: View {
    @StateObject private var viewModel: StartGameViewModel
    @Environment(\.dismiss) var dismiss
    @State private var isStartGame = false
    @State private var truthSelected = false
    @State private var dareSelected = false
    @State private var selectedMode: SelectedSpinTouch? = .touch

    let packID: UUID

    init(packID: UUID, gameService: GameService) {
        self.packID = packID
        _viewModel = StateObject(wrappedValue: StartGameViewModel(gameService: gameService))
    }

    private var selectedCards: [Card] {
        guard let pack = viewModel.pack else { return [] }
        var allowed: Set<CardType> = []
        if truthSelected { allowed.insert(.truth) }
        if dareSelected { allowed.insert(.dare) }
        return pack.cards.filter { allowed.contains($0.type) }
    }

    var titleView: some View {
        Text(viewModel.pack?.title ?? "")
            .font(
                Font.custom("SF Pro", size: 26)
                    .weight(.bold)
            )
            .foregroundColor(.black)
            .frame(width: 304, alignment: .topLeading)
    }

    var backButtonView: some View {
        Button {
            dismiss()
        } label: {
            Image(systemName: "xmark")
                .font(
                    Font.custom("SF Pro", size: 20)
                        .weight(.semibold)
                )
                .foregroundColor(.black.opacity(0.7))
        }
    }

    var authorTextView: some View {
        Text(viewModel.pack?.author?.username ?? "")
            .font(Font.custom("SF Pro", size: 16))
            .foregroundColor(.black)
    }

    var questionsCardButton: some View {
        ZStack {
            HStack(alignment: .center, spacing: 10) { }
                .padding(.horizontal, 22)
                .padding(.vertical, 13)
                .frame(width: 310, height: 110, alignment: .center)
                .background(Color(red: 0.98, green: 1, blue: 0.95))
                .cornerRadius(25)
                .overlay(
                    RoundedRectangle(cornerRadius: 25)
                        .inset(by: 0.5)
                        .stroke(.black.opacity(0.6), lineWidth: 1)
                )
                .offset(y: 8)

            HStack(alignment: .center, spacing: 10) { }
                .padding(.horizontal, 22)
                .padding(.vertical, 13)
                .frame(width: 326, height: 110, alignment: .center)
                .background(Color(red: 0.89, green: 0.85, blue: 0.96))
                .cornerRadius(25)
                .overlay(
                    RoundedRectangle(cornerRadius: 25)
                        .inset(by: 0.5)
                        .stroke(.black.opacity(0.6), lineWidth: 1)
                )
                .offset(y: 4)

            HStack(alignment: .center, spacing: 10) {
                Text(viewModel.pack?.cards.first?.text ?? "")
                    .font(Font.custom("SF Pro", size: 18))
                    .foregroundColor(.black)
                    .frame(width: 282.79517, alignment: .topLeading)
                    .opacity(0.9)
            }
            .padding(.horizontal, 22)
            .padding(.vertical, 13)
            .frame(width: 336, height: 110, alignment: .center)
            .background(Color(red: 0.98, green: 1, blue: 0.95))
            .cornerRadius(25)
            .overlay(
                RoundedRectangle(cornerRadius: 25)
                    .inset(by: 0.5)
                    .stroke(.black.opacity(0.6), lineWidth: 1)
            )
        }
    }

    var chooseModeTextView: some View {
        Text("Choose mode: ")
            .font(
                Font.custom("SF Pro", size: 23)
                    .weight(.semibold)
            )
            .foregroundColor(.black)
    }

    var infoTextView: some View {
        Image(systemName: "info.circle.fill")
            .font(Font.custom("SF Pro", size: 21))
            .foregroundColor(.black)
            .opacity(0.25)
    }

    var startButtonView: some View {
        Button {
            isStartGame.toggle()
        } label: {
            Text("Start")
                .font(
                    Font.custom("Arial", size: 19)
                        .weight(.bold)
                )
                .foregroundColor(.white)
                .padding(.vertical, 18)
                .frame(maxWidth: .infinity)
                .glossyBackground(color: Color(red: 0.52, green: 0.77, blue: 0))
        }
        .fullScreenCover(isPresented: $isStartGame) {
            switch selectedMode {
            case .spin:
                SpinGameView(cards: selectedCards)
            case .touch, nil:
                TouchGameView(cards: selectedCards)
            }
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .center, spacing: 0) {
                VStack(alignment: .leading, spacing: 5) {
                    HStack {
                        titleView
                        Spacer()
                        backButtonView
                    }
                    authorTextView
                }

                questionsCardButton
                    .padding(.top, 47)
                    .padding(.bottom, 26)

                HStack {
                    infoCardStartGame(icon: "rectangle.fill.on.rectangle.fill", text: "\((viewModel.pack?.cards.count ?? 0).compactCountString) cards")
                    infoCardStartGame(icon: "gamecontroller.fill", text: "\((viewModel.pack?.playsCount ?? 0).compactCountString) playes")
                }
                .padding(.trailing, 130)
                .padding(.bottom, 26)

                HStack {
                    chooseModeTextView
                    Spacer()
                    infoTextView
                }

                TruthDareView(
                    truthCount: viewModel.truthCount,
                    dareCount: viewModel.dareCount,
                    truthSelected: $truthSelected,
                    dareSelected: $dareSelected
                )
                .padding(.top, 20)

                TouchSpinView(selectedOption: $selectedMode)
                    .padding(.top, 14)

                startButtonView
                    .padding(.top, 14)
                    .disabled(selectedCards.isEmpty || selectedMode == nil)
                    .opacity(selectedCards.isEmpty || selectedMode == nil ? 0.5 : 1)
            }
            .padding(32)
        }
        .task {
            await viewModel.load(packID: packID)
        }
    }
}

#Preview {
    StartGameView(packID: Pack.mockForYou[0].id, gameService: MockGameService())
}
