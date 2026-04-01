//
//  ArticleDetailView.swift
//  Layman
//
//  Created by Harshit Kumar on 31/03/26.
//

import SwiftUI

struct ArticleDetailView: View {

    let article: Article

    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = ArticleViewModel()

    @State private var currentCard: Int = 0
    @State private var showSafari: Bool = false
    @State private var showChat: Bool = false
    @State private var bookmarkScale: CGFloat = 1.0
    @State private var pulseScale: CGFloat = 1.0

    var body: some View {
        ZStack {
            Color.screenBackground
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // ── 1. Custom Top Bar ──
                topBar

                // ── Scrollable Content ──
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {

                        // ── 2. Headline ──
                        Text(article.laymanTitle)
                            .font(.title3)
                            .bold()
                            .foregroundColor(Color.primaryText)
                            .lineLimit(2)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 16)
                            .padding(.top, 12)

                        // ── 3. Article Image ──
                        articleImage

                        // ── 4. Content Cards ──
                        contentCards

                        Spacer(minLength: 80)
                    }
                }
            }
        }
        // ── 5. Fixed Bottom Button ──
        .safeAreaInset(edge: .bottom) {
            askLaymanButton
        }
        .navigationBarHidden(true)
        .navigationBarBackButtonHidden(true)
        .sheet(isPresented: $showSafari) {
            if let url = URL(string: article.sourceURL) {
                SafariView(url: url)
            }
        }
        .sheet(isPresented: $showChat) {
            ChatView(article: article)
        }
        .task {
            await viewModel.checkIfSaved(articleId: article.id)
            StreakManager.shared.recordArticleRead()
            HapticManager.light()
        }
    }

    // MARK: - Top Bar

    private var topBar: some View {
        HStack {
            // Back button
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(Color.primaryText)
                    .frame(width: 36, height: 36)
                    .background(Color.cardBackground)
                    .clipShape(Circle())
            }

            Spacer()

            HStack(spacing: 20) {
                // Link / Safari
                Button {
                    showSafari = true
                } label: {
                    Image(systemName: "link")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color.primaryText)
                }

                // Bookmark toggle with scale animation
                Button {
                    Task {
                        HapticManager.medium()
                        await viewModel.toggleSave(article: article)
                        // Bounce animation
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                            bookmarkScale = 1.3
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                                bookmarkScale = 1.0
                            }
                        }
                    }
                } label: {
                    Image(systemName: viewModel.isSaved ? "bookmark.fill" : "bookmark")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(viewModel.isSaved ? Color.accentOrange : Color.primaryText)
                        .scaleEffect(bookmarkScale)
                }

                // Share
                ShareLink(item: article.sourceURL) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color.primaryText)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    // MARK: - Article Image

    private var articleImage: some View {
        Group {
            if let imageURL = article.imageURL, let url = URL(string: imageURL) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    case .failure(_):
                        imagePlaceholder
                    case .empty:
                        ZStack {
                            Color.cardBackground
                            ShimmerEffect()
                        }
                    @unknown default:
                        imagePlaceholder
                    }
                }
                .frame(height: 180)
                .frame(maxWidth: .infinity)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 16))
            } else {
                imagePlaceholder
            }
        }
        .padding(.horizontal, 16)
    }

    private var imagePlaceholder: some View {
        LinearGradient(
            colors: [Color.accentOrange.opacity(0.4), Color.accentOrange.opacity(0.7)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .frame(height: 180)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            Image(systemName: "newspaper.fill")
                .font(.system(size: 36))
                .foregroundColor(.white.opacity(0.6))
        )
    }

    // MARK: - Content Cards (Paged)

    private var contentCards: some View {
        VStack(spacing: 10) {
            // Paged cards
            TabView(selection: $currentCard) {
                ForEach(0..<min(article.laymanSummary.count, 3), id: \.self) { index in
                    ContentCard(text: article.laymanSummary[index])
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(height: 200)
            .animation(.spring(response: 0.4, dampingFraction: 0.8), value: currentCard)

            // Dot indicators
            HStack(spacing: 6) {
                ForEach(0..<min(article.laymanSummary.count, 3), id: \.self) { index in
                    if index == currentCard {
                        Capsule()
                            .fill(Color.accentOrange)
                            .frame(width: 12, height: 6)
                    } else {
                        Circle()
                            .fill(Color.secondaryText.opacity(0.4))
                            .frame(width: 6, height: 6)
                    }
                }
            }
            .animation(.easeInOut(duration: 0.2), value: currentCard)
        }
    }

    // MARK: - Ask Layman Button (with pulse)

    private var askLaymanButton: some View {
        Button {
            showChat = true
        } label: {
            Text("✦ Ask Layman")
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(Color.accentOrange)
                .cornerRadius(25)
                .scaleEffect(pulseScale)
                .padding(.horizontal, 16)
                .padding(.bottom, 8)
        }
        .background(
            Color.screenBackground
                .shadow(color: .black.opacity(0.05), radius: 8, y: -4)
        )
        .onAppear {
            withAnimation(
                .easeInOut(duration: 1.5)
                .repeatForever(autoreverses: true)
            ) {
                pulseScale = 1.03
            }
        }
    }
}

#Preview {
    NavigationStack {
        ArticleDetailView(article: Article(
            id: "1",
            title: "Apple Announces New Developer Tools",
            laymanTitle: "Apple just dropped new dev tools",
            description: "A long description here...",
            laymanSummary: [
                "Apple just announced their latest set of developer tools that make building apps faster than ever before using new technology.",
                "The new Xcode update includes AI-powered code completion and real-time previews that help developers see changes instantly on screen.",
                "Developers can now build apps for all Apple platforms from a single codebase, reducing time and effort significantly for teams."
            ],
            imageURL: nil,
            sourceURL: "https://apple.com",
            publishedAt: "2026-03-31"
        ))
    }
}
