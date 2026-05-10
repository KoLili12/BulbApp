//
//  StartGameView.swift
//  BulbApp
//
//  Created by Николай Жирнов on 03.11.2025.
//

import SwiftUI

struct StartGameView: View {
    @StateObject private var viewModel: StartGameViewModel
    @Environment(\.dismiss) var dismiss
    @State private var isStartGame = false
    
    let cardId: Int
    
    init(cardId: Int, gameService: GameService) {
        self.cardId = cardId
        _viewModel = StateObject(wrappedValue: StartGameViewModel(gameService: gameService))
    }
    
    var interviewYourselfTextView: some View {
        Text(viewModel.questionPack?.title ?? "")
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
        Text(viewModel.questionPack?.author ?? "")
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
                Text(viewModel.questionPack?.questions[0].text ?? "")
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
    
    var chooseModeTextView: some  View {
        Text("Choose mode: ")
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
                .padding(.top, 18)
                .padding(.bottom, 18)
                .frame(maxWidth: .infinity)
                .background(
                    ZStack {
                        Color(red: 0.52, green: 0.77, blue: 0)
                        RoundedRectangle(cornerRadius: 25)
                            .stroke(Color.black.opacity(0.4), lineWidth: 1)
                            .blur(radius: 2)
                            .offset(x: -2, y: -1) // сдвиг вправо-вниз
                            .mask(RoundedRectangle(cornerRadius: 28))
                    }
                )
                .clipShape(RoundedRectangle(cornerRadius: 28))
                .shadow(color: .black.opacity(0.4), radius: 3, x: 2, y: 4)
        }
        .fullScreenCover(isPresented: $isStartGame) {
            TouchGameView()
        }
        
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .center, spacing: 0) {
                VStack(alignment: .leading, spacing: 5) {
                    HStack {
                        interviewYourselfTextView
                        Spacer()
                        backButtonView
                    }
                    authorTextView
                }
                
                questionsCardButton
                    .padding(.top, 47)
                    .padding(.bottom, 26)
                
                HStack {
                    infoCardStartGame(icon: "rectangle.fill.on.rectangle.fill", text: "\(viewModel.questionPack?.questions.count ?? 0) card")
                    infoCardStartGame(icon: "gamecontroller.fill", text: "\(viewModel.questionPack?.playsCount ?? 0) playes")
                }
                .padding(.trailing, 130)
                .padding(.bottom, 26)
                
                HStack {
                    chooseModeTextView
                    Spacer()
                    infoTextView
                }
                
                TruthDareView()
                    .padding(.top, 20)
                
                TouchSpinView()
                    .padding(.top, 14)
                
                startButtonView
                    .padding(.top, 14)
                
                
            }
            .padding(32)
        }
        .task {
            await viewModel.load(cardId: cardId)
        }
    }
}

#Preview {
    StartGameView(cardId: Card.mockForYou[0].id, gameService: MockGameService())
}
