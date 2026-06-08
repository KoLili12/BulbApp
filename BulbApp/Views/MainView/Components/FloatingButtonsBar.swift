//
//  FloatingButtonsBar.swift
//  BulbApp
//
//  Created by Николай Жирнов on 11.05.2026.
//

import SwiftUI

struct FloatingButtonsBar: View {
    var onSearch: () -> Void = { }
    var onTruthOrDare: () -> Void = { }
    var onTests: () -> Void = { }
    var onQuizzes: () -> Void = { }
    var onFriendshipBook: () -> Void = { }

    var body: some View {
        HStack {
            FloatingCircleButton(systemImage: "magnifyingglass") {
                onSearch()
            }

            Spacer()

            CreateMenuButton(
                onTruthOrDare: onTruthOrDare,
                onTests: onTests,
                onQuizzes: onQuizzes,
                onFriendshipBook: onFriendshipBook
            )
        }
        .padding(.horizontal, 20)
    }
}

private let floatingButtonSize: CGFloat = 64
private let floatingIconColor = Color(red: 69/255, green: 69/255, blue: 69/255)

private struct FloatingButtonBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .frame(width: floatingButtonSize, height: floatingButtonSize)
            .background(Color.white.opacity(0.5))
            .clipShape(Circle())
            .shadow(color: .black.opacity(0.25), radius: 4, x: 2, y: 2)
    }
}

struct FloatingCircleButton: View {
    let systemImage: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 25, weight: .medium))
                .foregroundStyle(floatingIconColor)
                .modifier(FloatingButtonBackground())
        }
    }
}

struct CreateMenuButton: View {
    var onTruthOrDare: () -> Void
    var onTests: () -> Void
    var onQuizzes: () -> Void
    var onFriendshipBook: () -> Void

    var body: some View {
        Menu {
            Button {
                onTruthOrDare()
            } label: {
                Label("Create Truth or Dare", systemImage: "flame")
            }

            Button {
                onTests()
            } label: {
                Label("Create Tests", systemImage: "testtube.2")
            }

            Button {
                onQuizzes()
            } label: {
                Label("Create Quizzes", systemImage: "questionmark.app")
            }

            Button {
                onFriendshipBook()
            } label: {
                Label("New friendship book", systemImage: "book")
            }
        } label: {
            Image(systemName: "plus")
                .font(.system(size: 25, weight: .medium))
                .foregroundStyle(floatingIconColor)
                .modifier(FloatingButtonBackground())
        }
    }
}
