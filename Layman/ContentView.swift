//
//  ContentView.swift
//  Layman
//
//  Created by Harshit Kumar on 31/03/26.
//

import SwiftUI

struct ContentView: View {

    @EnvironmentObject var authViewModel: AuthViewModel

    var body: some View {
        Group {
            if authViewModel.isLoggedIn {
                mainTabView
            } else {
                WelcomeView()
                    .environmentObject(authViewModel)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: authViewModel.isLoggedIn)
    }

    // MARK: - Main Tab Bar

    private var mainTabView: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }

            SavedView()
                .tabItem {
                    Label("Saved", systemImage: "bookmark.fill")
                }

            ProfileView()
                .environmentObject(authViewModel)
                .tabItem {
                    Label("Profile", systemImage: "person.fill")
                }
        }
        .accentColor(Color.accentOrange)
    }
}

#Preview {
    ContentView()
        .environmentObject(AuthViewModel())
}
