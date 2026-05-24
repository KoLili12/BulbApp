//
//  TopChallengesCardView.swift
//  BulbApp
//

import SwiftUI

struct TopChallengesCardView: View {
    let onExit: () -> Void
    let cards: [Card]
    @Binding var currentIndex: Int

    private var currentCard: Card? {
        cards.indices.contains(currentIndex) ? cards[currentIndex] : nil
    }

    private var typeTitle: String {
        switch currentCard?.type {
        case .truth: return "Truth"
        case .dare: return "Dare"
        case nil: return ""
        }
    }

    private var typeColor: Color {
        switch currentCard?.type {
        case .truth: return Color(red: 0.52, green: 0.77, blue: 0)
        case .dare: return Color(red: 0.4, green: 0.2, blue: 0.9)
        case nil: return .gray
        }
    }

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            GeometryReader { geo in
                let progress = cards.isEmpty ? 0 : Double(currentIndex + 1) / Double(cards.count)

                RoundedRectangle(cornerRadius: 28)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(hex: "86F7EA"),
                                Color(hex: "58A2F7")
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .mask(alignment: .leading) {
                        Rectangle()
                            .frame(width: geo.size.width * progress)
                    }
                    .animation(.easeInOut(duration: 0.3), value: currentIndex)
            }
            .offset(y: 8)

            VStack(spacing: 0) {
                Spacer(minLength: 50)
                HStack {
                    Button(action: onExit) {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 14, weight: .semibold))
                            Text("Exit")
                                .font(.system(size: 16, weight: .medium))
                        }
                        .foregroundColor(.black.opacity(0.7))
                    }

                    Spacer()

                    Text("\(currentIndex + 1)/\(cards.count)")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.black.opacity(0.7))
                }
                .overlay {
                    Text(typeTitle)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 1)
                        .background(typeColor)
                        .clipShape(Capsule())
                        .animation(.easeInOut(duration: 0.3), value: typeTitle)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 12)

                TabView(selection: $currentIndex) {
                    ForEach(cards.indices, id: \.self) { index in
                        Text(cards[index].text)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.black)
                            .multilineTextAlignment(.leading)
                            .lineSpacing(4)
                            .padding(.horizontal, 20)
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: 200)
            .background(.white)
            .clipShape(RoundedRectangle(cornerRadius: 28))
        }
        .frame(height: 206)
        .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
    }
}

#Preview {
    StatefulPreviewWrapper(0) { binding in
        ZStack {
            Color(red: 0.4, green: 0.2, blue: 0.9)
                .ignoresSafeArea()

            VStack {
                TopChallengesCardView(
                    onExit: {},
                    cards: Pack.mockInterviewYourself.cards,
                    currentIndex: binding
                )
                Spacer()
            }
            .ignoresSafeArea()
        }
    }
}

private struct StatefulPreviewWrapper<Value, Content: View>: View {
    @State var value: Value
    let content: (Binding<Value>) -> Content

    init(_ value: Value, @ViewBuilder content: @escaping (Binding<Value>) -> Content) {
        _value = State(wrappedValue: value)
        self.content = content
    }

    var body: some View {
        content($value)
    }
}
