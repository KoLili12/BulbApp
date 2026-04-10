//
//  TruthDareView.swift
//  BulbApp
//
//  Created by Николай Жирнов on 05.11.2025.
//
import SwiftUI

struct TruthDareView: View {
    @State private var truthCount = 20
    @State private var dareCount = 12
    @State private var selectedOption: String? = nil
    
    var body: some View {
        VStack(spacing: 0) {
            
            // Truth Button
            Button(action: {
                selectedOption = "truth"
            }) {
                optionRow(
                    title: "Truth",
                    image: "eye",
                    count: truthCount,
                    isSelected: selectedOption == "truth"
                )
            }
            
            Divider()
                .background(Color.gray.opacity(0.2))
                .padding(.horizontal, 20)
            
            // Dare Button
            Button(action: {
                selectedOption = "dare"
            }) {
                optionRow(
                    title: "Dare",
                    image: "lips",
                    count: dareCount,
                    isSelected: selectedOption == "dare"
                )
            }
        }
        .background(Color(red: 0.94, green: 0.94, blue: 0.94))
        .cornerRadius(25)
        .frame(height: 162)
    }
    
    @ViewBuilder
    private func optionRow(title: String, image: String, count: Int, isSelected: Bool) -> some View {
        HStack {
            Image(image)
                .resizable()
                .scaledToFit()
                .frame(width: 75, height: 44)
                .clipped()
            Text(title)
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(isSelected ? .white : .black)
            
            Spacer()
            
            Text("\(count)")
                .font(.system(size: 16, weight: .medium))
                .opacity(0.7)
                .foregroundColor(isSelected ? .white.opacity(0.8) : .gray)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(
            isSelected ?
            Color(red: 0.35, green: 0, blue: 0.81) :
            Color(red: 0.94, green: 0.94, blue: 0.94)
        )
    }
}

