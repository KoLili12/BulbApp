//
//  TruthDareView.swift
//  BulbApp
//

import SwiftUI

struct TruthDareView: View {
    let truthCount: Int
    let dareCount: Int

    @Binding var truthSelected: Bool
    @Binding var dareSelected: Bool

    var body: some View {
        VStack(spacing: 0) {
            Button(action: { truthSelected.toggle() }) {
                optionRow(
                    title: "Truth",
                    image: "eye",
                    count: truthCount,
                    isSelected: truthSelected
                )
            }

            Rectangle()
                .fill(
                    truthSelected && dareSelected
                        ? Color(red: 0.35, green: 0, blue: 0.81)
                        : Color.gray.opacity(0.2)
                )
                .frame(height: 1)
                .padding(.horizontal, truthSelected && dareSelected ? 0 : 20)

            Button(action: { dareSelected.toggle() }) {
                optionRow(
                    title: "Dare",
                    image: "lips",
                    count: dareCount,
                    isSelected: dareSelected
                )
            }
        }
        .frame(height: 162)
        .glossyBackground(color: Color(red: 0.94, green: 0.94, blue: 0.94), cornerRadius: 25)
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
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            isSelected
                ? Color(red: 0.35, green: 0, blue: 0.81)
                : Color.clear
        )
    }
}
