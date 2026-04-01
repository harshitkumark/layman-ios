//
//  LaymanApp.swift
//  Layman
//
//  Created by Harshit Kumar on 31/03/26.
//

import SwiftUI

@main
struct LaymanApp: App {

    @StateObject private var authViewModel = AuthViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authViewModel)
        }
    }
}
