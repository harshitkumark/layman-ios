//
//  AuthViewModel.swift
//  Layman
//
//  Created by Harshit Kumar on 31/03/26.
//

import Foundation
import Combine
import SwiftUI

/// Manages authentication state across the app.
/// Injected as an `@EnvironmentObject` so every view can react to login/logout.
@MainActor
final class AuthViewModel: ObservableObject {

    // MARK: - Published State

    /// `true` when a user is authenticated (either from persisted session or fresh login).
    @Published var isLoggedIn: Bool = false

    /// Human-readable error message to display on the Auth screen.
    @Published var errorMessage: String = ""

    /// `true` while an auth request is in flight.
    @Published var isLoading: Bool = false

    // MARK: - Private

    private let supabase = SupabaseService.shared

    // MARK: - Init

    init() {
        // Check for a persisted session on launch.
        // The Supabase Swift SDK automatically persists the session in Keychain.
        if supabase.hasSession {
            isLoggedIn = true
        }
    }

    // MARK: - Auth Actions

    /// Create a new account.
    func signUp(email: String, password: String) async {
        errorMessage = ""
        isLoading = true
        defer { isLoading = false }

        do {
            try await supabase.signUp(email: email, password: password)
            // If email confirmation is disabled, user is logged in immediately.
            // Otherwise currentUser will be non-nil after confirmation.
            if supabase.currentUser != nil {
                isLoggedIn = true
            } else {
                errorMessage = "Check your email to confirm your account."
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Sign in to an existing account.
    func signIn(email: String, password: String) async {
        errorMessage = ""
        isLoading = true
        defer { isLoading = false }

        do {
            try await supabase.signIn(email: email, password: password)
            isLoggedIn = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Sign out and return to the Welcome screen.
    func signOut() async {
        errorMessage = ""
        do {
            try await supabase.signOut()
            isLoggedIn = false
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
