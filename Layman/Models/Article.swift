//
//  Article.swift
//  Layman
//
//  Created by Harshit Kumar on 31/03/26.
//

import Foundation

/// Represents a news article with both the original data and the
/// "layman-ified" rewrites used throughout the app.
struct Article: Codable, Identifiable {
    /// Unique identifier (maps to `article_id` from NewsData.io).
    let id: String

    /// Original headline from the news source.
    let title: String

    /// Rewritten, casual headline (max 52 chars).
    let laymanTitle: String

    /// Original description / body from the news source.
    let description: String

    /// Three simplified summary cards (28-35 words each, 2 sentences).
    let laymanSummary: [String]

    /// URL string for the article's thumbnail image (may be nil).
    let imageURL: String?

    /// URL string pointing to the full article on the source website.
    let sourceURL: String

    /// ISO-8601 publication date from the API.
    let publishedAt: String
}
