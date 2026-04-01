//
//  ProfileView.swift
//  Layman
//
//  Created by Harshit Kumar on 31/03/26.
//

import SwiftUI
import Auth

struct ProfileView: View {

    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var savedViewModel = SavedViewModel()

    var body: some View {
        ZStack {
            Color.screenBackground
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()
                    .frame(height: 60)

                // ── Avatar ──
                Circle()
                    .fill(Color.accentOrange)
                    .frame(width: 80, height: 80)
                    .overlay(
                        Text(avatarLetter)
                            .font(.title)
                            .bold()
                            .foregroundColor(.white)
                    )

                // ── Email ──
                Text(userEmail)
                    .font(.headline)
                    .foregroundColor(Color.primaryText)
                    .padding(.top, 12)

                // ── Member since ──
                Text("Member since \(memberSince)")
                    .font(.caption)
                    .foregroundColor(Color.secondaryText)
                    .padding(.top, 4)

                // ── Saved count ──
                HStack(spacing: 6) {
                    Image(systemName: "bookmark.fill")
                        .font(.system(size: 13))
                        .foregroundColor(Color.accentOrange)

                    Text("\(savedViewModel.savedArticles.count) articles saved")
                        .font(.subheadline)
                        .foregroundColor(Color.primaryText)
                }
                .padding(.top, 16)

                // ── Reading Streak Card ──
                HStack(spacing: 20) {
                    // Streak
                    VStack(spacing: 4) {
                        Text(StreakManager.shared.streakEmoji)
                            .font(.title)
                        Text("\(StreakManager.shared.currentStreak)")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(Color.primaryText)
                        Text("Day Streak")
                            .font(.caption)
                            .foregroundColor(Color.secondaryText)
                    }

                    Divider()
                        .frame(height: 50)

                    // Articles read
                    VStack(spacing: 4) {
                        Text("📰")
                            .font(.title)
                        Text("\(StreakManager.shared.totalArticlesRead)")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(Color.primaryText)
                        Text("Articles Read")
                            .font(.caption)
                            .foregroundColor(Color.secondaryText)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .padding(.horizontal, 24)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.cardBackground)
                )
                .padding(.top, 16)

                // ── Divider ──
                Divider()
                    .padding(.horizontal, 40)
                    .padding(.vertical, 24)

                // ── Settings Rows ──
                VStack(spacing: 0) {
                    profileRow(icon: "bell.fill", title: "Notifications")
                    profileRow(icon: "questionmark.circle.fill", title: "Help & Support")
                    profileRow(icon: "shield.fill", title: "Privacy Policy")
                }
                .padding(.horizontal, 16)

                Spacer()

                // ── Sign Out ──
                Button {
                    Task {
                        await authViewModel.signOut()
                    }
                } label: {
                    Text("Sign Out")
                        .font(.headline)
                        .foregroundColor(.red)
                }
                .padding(.bottom, 40)
            }
            .padding(.horizontal, 32)
        }
    }

    // MARK: - Profile Row

    private func profileRow(icon: String, title: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(Color.accentOrange)
                .frame(width: 24)

            Text(title)
                .font(.subheadline)
                .foregroundColor(Color.primaryText)

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(Color.secondaryText)
        }
        .padding(.vertical, 14)
    }

    // MARK: - Computed

    private var userEmail: String {
        SupabaseService.shared.currentUser?.email ?? "user@example.com"
    }

    private var avatarLetter: String {
        let email = userEmail
        return String(email.prefix(1)).uppercased()
    }

    private var memberSince: String {
        if let date = SupabaseService.shared.currentUser?.createdAt {
            let formatter = DateFormatter()
            formatter.dateFormat = "MMM yyyy"
            return formatter.string(from: date)
        }
        return "2026"
    }
}

#Preview {
    ProfileView()
        .environmentObject(AuthViewModel())
}
