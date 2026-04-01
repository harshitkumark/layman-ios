//
//  ArticleRow.swift
//  Layman
//
//  Created by Harshit Kumar on 31/03/26.
//

import SwiftUI

struct ArticleRow: View {

    let article: Article
    @State private var isPressed = false

    var body: some View {
        HStack(spacing: 12) {
            // ── Thumbnail ──
            if let imageURL = article.imageURL, let url = URL(string: imageURL) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 64, height: 64)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    case .failure(_):
                        thumbnailPlaceholder
                    case .empty:
                        ZStack {
                            Color.cardBackground
                                .frame(width: 64, height: 64)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            ShimmerEffect()
                                .frame(width: 64, height: 64)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    @unknown default:
                        thumbnailPlaceholder
                    }
                }
            } else {
                thumbnailPlaceholder
            }

            // ── Text ──
            VStack(alignment: .leading, spacing: 4) {
                Text(article.laymanTitle)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(Color.primaryText)
                    .lineLimit(3)
                    .multilineTextAlignment(.leading)

                Text(sourceName)
                    .font(.caption)
                    .foregroundColor(Color.secondaryText)
            }

            Spacer()
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.cardBackground)
                .shadow(color: .black.opacity(0.04), radius: 4, y: 2)
        )
        .padding(.horizontal, 16)
        .padding(.vertical, 4)
        .scaleEffect(isPressed ? 0.97 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isPressed)
        .onLongPressGesture(minimumDuration: .infinity, pressing: { pressing in
            isPressed = pressing
        }, perform: {})
    }

    // ── Placeholder Thumbnail ──
    private var thumbnailPlaceholder: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(Color.cardBackground)
            .frame(width: 64, height: 64)
            .overlay(
                Image(systemName: "newspaper")
                    .font(.system(size: 20))
                    .foregroundColor(Color.secondaryText.opacity(0.5))
            )
    }

    // ── Extract source name from URL ──
    private var sourceName: String {
        guard !article.sourceURL.isEmpty,
              let host = URL(string: article.sourceURL)?.host else {
            return "News"
        }
        return host
            .replacingOccurrences(of: "www.", with: "")
            .components(separatedBy: ".")
            .first?
            .capitalized ?? "News"
    }
}

#Preview {
    VStack {
        ArticleRow(article: Article(
            id: "1", title: "Test Article",
            laymanTitle: "Big Tech just dropped a huge update for devs",
            description: "Desc", laymanSummary: ["a", "b", "c"],
            imageURL: nil, sourceURL: "https://www.techcrunch.com/article",
            publishedAt: "2026-03-31"
        ))
    }
    .padding(.vertical)
    .background(Color.screenBackground)
}
