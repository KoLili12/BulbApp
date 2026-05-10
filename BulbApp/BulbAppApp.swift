//
//  BulbAppApp.swift
//  BulbApp
//
//  Created by Николай Жирнов on 28.10.2025.
//

import SwiftUI

@main
struct BulbAppApp: App {
    @State private var isLoggedIn: Bool = false
    
    var body: some Scene {
        WindowGroup {
            Group {
                if isLoggedIn {
                    MainView()
                } else {
                    LoginView(isLoggedIn: $isLoggedIn)
                }
            }
            .animation(.default, value: isLoggedIn)
        }
        .environment(\.appEnvironment, .mock)
    }
}
