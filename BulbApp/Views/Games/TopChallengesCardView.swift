//
//  TopChallengesCardView.swift
//  BulbApp
//
//  Created by Николай Жирнов on 23.12.2025.
//

import SwiftUI

struct TopChallengesCardView: View {
    let onExit: () -> Void
        let challengeType: ChallengeType
        let challenges: [String]
        
        @State private var currentIndex: Int = 0
        
        enum ChallengeType {
            case dare
            case truth
            
            var title: String {
                switch self {
                case .dare: return "Dare"
                case .truth: return "Truth"
                }
            }
            
            var color: Color {
                switch self {
                case .dare: return Color(red: 0.4, green: 0.2, blue: 0.9)
                case .truth: return Color(red: 0.2, green: 0.6, blue: 0.9)
                }
            }
        }
        
        var body: some View {
            VStack(spacing: 0) {
                // Header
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
                    
                    Text("\(currentIndex + 1)/\(challenges.count)")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.black.opacity(0.7))
                }
                .overlay {
                    Text(challengeType.title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 1)
                        .background(challengeType.color)
                        .clipShape(Capsule())
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 12)
                
                // Challenge text with swipe
                TabView(selection: $currentIndex) {
                    ForEach(challenges.indices, id: \.self) { index in
                        Text(challenges[index])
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
                
                // Page indicators
                HStack(spacing: 8) {
                    ForEach(challenges.indices, id: \.self) { index in
                        Circle()
                            .fill(index == currentIndex ? challengeType.color : Color.gray.opacity(0.3))
                            .frame(
                                width: currentIndex == index ? 10 : 8,
                                height: currentIndex == index ? 10 : 8
                            )
                            .animation(.easeInOut(duration: 0.2), value: currentIndex)
                    }
                }
                .padding(.bottom, 20)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 200)
            .background(.white)
            .clipShape(RoundedRectangle(cornerRadius: 28))
            .overlay(
                RoundedRectangle(cornerRadius: 28)
                    .stroke(Color.black.opacity(0.08), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
        }
    }

    // MARK: - Preview

    #Preview {
        ZStack {
            Color(red: 0.4, green: 0.2, blue: 0.9)
                .ignoresSafeArea()
            
            VStack {
                TopChallengesCardView(
                    onExit: {},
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
                        "Call a friend and sing Happy Birthday to them.",
                        "Dance the Trump dance without music for 30 seconds and then imitate his manner of speaking in the next round.",
                        "Do 10 push-ups right now!",
                        "Speak in a British accent for the next 3 rounds.",
                        "Let the group pick a song and you must dance to it.",
                        "Call a friend and sing Happy Birthday to them.",
                        "Dance the Trump dance without music for 30 seconds and then imitate his manner of speaking in the next round.",
                        "Do 10 push-ups right now!",
                        "Speak in a British accent for the next 3 rounds.",
                        "Let the group pick a song and you must dance to it.",
                        "Call a friend and sing Happy Birthday to them.",
                        
                    ]
                )
                .padding(.horizontal, 16)
                
                Spacer()
            }
        }
    }
