//
//  SupabaseService.swift
//  Layman
//
//  Created by Harshit Kumar on 31/03/26.
//

import Foundation
import Auth
import PostgREST
import Supabase

// MARK: - Supabase Database Row

/// Mirrors the `saved_articles` table in Supabase.
/// Uses snake_case column names via CodingKeys.
struct SavedArticleRow: Codable {
    let id: String
    let userId: UUID
    let articleId: String
    let title: String
    let laymanTitle: String
    let description: String
    let laymanSummary: [String]
    let imageURL: String?
    let sourceURL: String
    let publishedAt: String
    let savedAt: String?

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case articleId = "article_id"
        case title
        case laymanTitle = "layman_title"
        case description
        case laymanSummary = "layman_summary"
        case imageURL = "image_url"
        case sourceURL = "source_url"
        case publishedAt = "published_at"
        case savedAt = "saved_at"
    }

    /// Convert back to the app's `Article` model.
    func toArticle() -> Article {
        Article(
            id: articleId,
            title: title,
            laymanTitle: laymanTitle,
            description: description,
            laymanSummary: laymanSummary,
            imageURL: imageURL,
            sourceURL: sourceURL,
            publishedAt: publishedAt
        )
    }
}

// MARK: - Insert payload (no id or savedAt — server generates those)

struct SavedArticleInsert: Encodable {
    let userId: UUID
    let articleId: String
    let title: String
    let laymanTitle: String
    let description: String
    let laymanSummary: [String]
    let imageURL: String?
    let sourceURL: String
    let publishedAt: String

    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case articleId = "article_id"
        case title
        case laymanTitle = "layman_title"
        case description
        case laymanSummary = "layman_summary"
        case imageURL = "image_url"
        case sourceURL = "source_url"
        case publishedAt = "published_at"
    }
}

// MARK: - SupabaseService Singleton

@MainActor
final class SupabaseService {

    /// Shared singleton instance.
    static let shared = SupabaseService()

    /// The Supabase client — initialized once from Config values.
    let client: SupabaseClient

    private init() {
        guard let url = URL(string: Config.supabaseURL) else {
            fatalError("⚠️ Invalid SUPABASE_URL in Config. Got: \(Config.supabaseURL)")
        }
        self.client = SupabaseClient(
            supabaseURL: url,
            supabaseKey: Config.supabaseAnonKey
        )
    }

    // MARK: - Auth

    /// The currently authenticated user, or `nil`.
    var currentUser: User? {
        client.auth.currentUser
    }

    /// Sign up with email and password.
    func signUp(email: String, password: String) async throws {
        try await client.auth.signUp(email: email, password: password)
    }

    /// Sign in with email and password.
    func signIn(email: String, password: String) async throws {
        try await client.auth.signIn(email: email, password: password)
    }

    /// Sign out the current user.
    func signOut() async throws {
        try await client.auth.signOut()
    }

    /// Returns `true` if there is a persisted session (user stayed logged in).
    var hasSession: Bool {
        client.auth.currentUser != nil
    }

    // MARK: - Saved Articles (CRUD)

    private let table = "saved_articles"

    /// Save (bookmark) an article for the currently logged-in user.
    func saveArticle(_ article: Article) async throws {
        guard let userId = currentUser?.id else {
            throw SupabaseServiceError.notLoggedIn
        }

        let row = SavedArticleInsert(
            userId: userId,
            articleId: article.id,
            title: article.title,
            laymanTitle: article.laymanTitle,
            description: article.description,
            laymanSummary: article.laymanSummary,
            imageURL: article.imageURL,
            sourceURL: article.sourceURL,
            publishedAt: article.publishedAt
        )

        try await client
            .from(table)
            .insert(row)
            .execute()
    }

    /// Remove a saved article by its `article_id`.
    func unsaveArticle(articleId: String) async throws {
        guard let userId = currentUser?.id else {
            throw SupabaseServiceError.notLoggedIn
        }

        try await client
            .from(table)
            .delete()
            .eq("article_id", value: articleId)
            .eq("user_id", value: userId)
            .execute()
    }

    /// Fetch all saved articles for the current user.
    func fetchSavedArticles() async throws -> [Article] {
        guard let userId = currentUser?.id else {
            throw SupabaseServiceError.notLoggedIn
        }

        let rows: [SavedArticleRow] = try await client
            .from(table)
            .select()
            .eq("user_id", value: userId)
            .order("saved_at", ascending: false)
            .execute()
            .value

        return rows.map { $0.toArticle() }
    }

    /// Check whether a specific article is already saved.
    func isArticleSaved(articleId: String) async throws -> Bool {
        guard let userId = currentUser?.id else {
            return false
        }

        let count = try await client
            .from(table)
            .select("*", head: true, count: .exact)
            .eq("article_id", value: articleId)
            .eq("user_id", value: userId)
            .execute()
            .count

        return (count ?? 0) > 0
    }
}

// MARK: - Errors

enum SupabaseServiceError: LocalizedError {
    case notLoggedIn

    var errorDescription: String? {
        switch self {
        case .notLoggedIn:
            return "You must be logged in to perform this action."
        }
    }
}
