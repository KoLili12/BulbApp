//
//  TouchSpinView.swift
//  BulbApp
//
//  Created by Николай Жирнов on 08.11.2025.
//

import SwiftUI

struct TouchSpinView: View {
    @State private var selectedOption: SelectedSpinTouch?
    
    var body: some View {
        HStack(spacing: 13) {
            
            Button {
                selectedOption = .touch
            } label: {
                createSpinTouchButton(name: "Touch", image: "hand", isSelected: selectedOption == .touch)
            }
            
            Button {
                selectedOption = .spin
            } label: {
                createSpinTouchButton(name: "Spin", image: "bottle", isSelected: selectedOption == .spin)
            }
            
        }
    }
    
    @ViewBuilder
    private func createSpinTouchButton(name: String, image: String, isSelected: Bool) -> some View {
        RoundedRectangle(cornerRadius: 28)
            .frame(width: 160, height: 160)
            .foregroundColor(isSelected ?
                             Color(red: 0.35, green: 0, blue: 0.81) :
                                Color(red: 0.94, green: 0.94, blue: 0.94)
            )
            .overlay {
                VStack(spacing: 12) {
                    Image(image)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 157, height: 88)
                    Text(name)
                        .font(
                            Font.custom("SF Pro", size: 18)
                                .weight(.medium)
                        )
                        .foregroundColor(isSelected ? .white : Color(red: 0.03, green: 0.03, blue: 0.03))
                }
            }
        
    }
}

#Preview {
    TouchSpinView()
}

enum SelectedSpinTouch: String {
    case spin = "Spin"
    case touch = "Touch"
}
