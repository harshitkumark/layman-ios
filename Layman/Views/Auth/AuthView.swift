//
//  AuthView.swift
//  Layman
//
//  Created by Harshit Kumar on 31/03/26.
//

import SwiftUI

struct AuthView: View {

    // MARK: - Environment

    @EnvironmentObject var authViewModel: AuthViewModel

    // MARK: - State

    @State private var email: String = ""
    @State private var password: String = ""
    @State private var isSignUp: Bool = false   // false = Login, true = Sign Up

    var body: some View {
        ZStack {
            // ── Background ──
            Color.screenBackground
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {

                    Spacer()
                        .frame(height: 40)

                    // ── Logo ──
                    Text("Layman")
                        .font(.title2)
                        .bold()
                        .foregroundColor(Color.primaryText)

                    // ── Login / Sign Up Toggle ──
                    HStack(spacing: 0) {
                        Button {
                            withAnimation { isSignUp = false }
                        } label: {
                            Text("Login")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundColor(!isSignUp ? .white : Color.primaryText)
                                .frame(maxWidth: .infinity)
                                .frame(height: 44)
                                .background(
                                    !isSignUp ? Color.accentOrange : Color.clear
                                )
                                .cornerRadius(12)
                        }

                        Button {
                            withAnimation { isSignUp = true }
                        } label: {
                            Text("Sign Up")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundColor(isSignUp ? .white : Color.primaryText)
                                .frame(maxWidth: .infinity)
                                .frame(height: 44)
                                .background(
                                    isSignUp ? Color.accentOrange : Color.clear
                                )
                                .cornerRadius(12)
                        }
                    }
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.cardBackground)
                    )

                    // ── Form Fields ──
                    VStack(spacing: 16) {
                        // Email
                        ZStack(alignment: .leading) {
                            if email.isEmpty {
                                Text("Email")
                                    .foregroundColor(.gray)
                                    .padding(.horizontal, 14)
                            }
                            TextField("", text: $email)
                                .keyboardType(.emailAddress)
                                .textContentType(.emailAddress)
                                .autocapitalization(.none)
                                .disableAutocorrection(true)
                                .foregroundColor(Color.primaryText)
                                .padding(.horizontal, 14)
                        }
                        .frame(height: 50)
                        .background(Color.cardBackground)
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.borderDivider, lineWidth: 1)
                        )

                        // Password
                        ZStack(alignment: .leading) {
                            if password.isEmpty {
                                Text("Password")
                                    .foregroundColor(.gray)
                                    .padding(.horizontal, 14)
                            }
                            SecureField("", text: $password)
                                .textContentType(isSignUp ? .newPassword : .password)
                                .foregroundColor(Color.primaryText)
                                .padding(.horizontal, 14)
                        }
                        .frame(height: 50)
                        .background(Color.cardBackground)
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.borderDivider, lineWidth: 1)
                        )
                    }

                    // ── Submit Button ──
                    Button {
                        HapticManager.medium()
                        Task {
                            if isSignUp {
                                await authViewModel.signUp(email: email, password: password)
                            } else {
                                await authViewModel.signIn(email: email, password: password)
                            }
                        }
                    } label: {
                        Text(isSignUp ? "Sign Up" : "Login")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color.accentOrange)
                            .cornerRadius(14)
                    }
                    .disabled(email.isEmpty || password.isEmpty)
                    .opacity(email.isEmpty || password.isEmpty ? 0.6 : 1)

                    // ── Error Message ──
                    if !authViewModel.errorMessage.isEmpty {
                        Text(authViewModel.errorMessage)
                            .font(.caption)
                            .foregroundColor(.red)
                            .multilineTextAlignment(.center)
                            .transition(.opacity)
                    }

                    Spacer()
                }
                .padding(.horizontal, 24)
            }

            // ── Loading Overlay ──
            if authViewModel.isLoading {
                Color.black.opacity(0.15)
                    .ignoresSafeArea()
                ProgressView()
                    .scaleEffect(1.3)
                    .tint(Color.accentOrange)
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                BackButton()
            }
        }
        .animation(.easeInOut(duration: 0.25), value: authViewModel.errorMessage)
        .animation(.easeInOut(duration: 0.25), value: authViewModel.isLoading)
    }
}

// MARK: - Back Button

/// Custom back button matching the app's style.
private struct BackButton: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Button {
            dismiss()
        } label: {
            Image(systemName: "chevron.left")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(Color.primaryText)
        }
    }
}

#Preview {
    NavigationStack {
        AuthView()
            .environmentObject(AuthViewModel())
    }
}
