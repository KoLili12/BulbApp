//
//  BulbAppApp.swift
//  BulbApp
//
//  Created by Николай Жирнов on 28.10.2025.
//

import SwiftUI

@main
struct BulbAppApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var session = SessionStore()

    var body: some Scene {
        WindowGroup {
            Group {
                if session.isAuthenticated {
                    MainView()
                } else {
                    LoginView()
                }
            }
            .animation(.default, value: session.isAuthenticated)
            .environmentObject(session)
            .environment(\.appEnvironment, .live(session: session))
            // Окно к этому моменту уже создано — ставим сохранённую тему до первого кадра.
            .onAppear { ThemeStore.shared.apply() }
        }
    }
}
