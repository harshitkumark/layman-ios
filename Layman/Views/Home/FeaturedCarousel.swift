//
//  FeaturedCarousel.swift
//  Layman
//
//  Created by Harshit Kumar on 31/03/26.
//

import SwiftUI
import Combine

struct FeaturedCarousel: View {

    let articles: [Article]
    @State private var currentIndex: Int = 0

    // Auto-scroll timer
    let timer = Timer.publish(every: 4, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 10) {
            // ── Paged TabView ──
            TabView(selection: $currentIndex) {
                ForEach(Array(articles.enumerated()), id: \.element.id) { index, article in
                    carouselCard(article)
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(height: 200)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .onReceive(timer) { _ in
                withAnimation(.easeInOut(duration: 0.5)) {
                    currentIndex = (currentIndex + 1) % max(articles.count, 1)
                }
            }

            // ── Custom Dot Indicators ──
            HStack(spacing: 6) {
                ForEach(0..<articles.count, id: \.self) { index in
                    Circle()
                        .fill(index == currentIndex ? Color.accentOrange : Color.secondaryText.opacity(0.4))
                        .frame(
                            width: index == currentIndex ? 8 : 5,
                            height: index == currentIndex ? 8 : 5
                        )
                        .animation(.easeInOut(duration: 0.2), value: currentIndex)
                }
            }
        }
    }

    // MARK: - Single Carousel Card

    private func carouselCard(_ article: Article) -> some View {
        ZStack(alignment: .bottomLeading) {
            // ── Background Image ──
            if let imageURL = article.imageURL, let url = URL(string: imageURL) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(height: 200)
                            .clipped()
                    case .failure(_):
                        placeholderGradient
                    case .empty:
                        shimmerView(height: 200)
                    @unknown default:
                        placeholderGradient
                    }
                }
            } else {
                placeholderGradient
            }

            // ── Gradient Overlay ──
            LinearGradient(
                colors: [.clear, .black.opacity(0.75)],
                startPoint: .init(x: 0.5, y: 0.4),
                endPoint: .bottom
            )

            // ── Title Text ──
            VStack(alignment: .leading, spacing: 4) {
                Text(article.laymanTitle)
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
            .padding(12)
        }
        .frame(height: 200)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // ── Placeholder for missing images ──
    private var placeholderGradient: some View {
        LinearGradient(
            colors: [Color.accentOrange.opacity(0.6), Color.accentOrange],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .frame(height: 200)
    }

    // ── Shimmer loading placeholder ──
    private func shimmerView(height: CGFloat) -> some View {
        ZStack {
            Color.cardBackground
            ShimmerEffect()
        }
        .frame(height: height)
    }
}

// MARK: - Shimmer Effect (reusable)

struct ShimmerEffect: View {
    @State private var phase: CGFloat = 0

    var body: some View {
        LinearGradient(
            colors: [
                Color.gray.opacity(0.15),
                Color.gray.opacity(0.3),
                Color.gray.opacity(0.15)
            ],
            startPoint: .init(x: phase - 0.5, y: 0.5),
            endPoint: .init(x: phase + 0.5, y: 0.5)
        )
        .onAppear {
            withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
                phase = 1.5
            }
        }
    }
}

#Preview {
    FeaturedCarousel(articles: [
        Article(id: "1", title: "Test", laymanTitle: "Big Tech just dropped a huge update", description: "Desc", laymanSummary: ["a", "b", "c"], imageURL: nil, sourceURL: "", publishedAt: ""),
        Article(id: "2", title: "Test 2", laymanTitle: "This startup raised $50M", description: "Desc", laymanSummary: ["a", "b", "c"], imageURL: nil, sourceURL: "", publishedAt: ""),
    ])
    .padding()
    .background(Color.screenBackground)
}
