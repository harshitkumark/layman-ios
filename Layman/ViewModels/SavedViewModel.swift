//
//  SavedViewModel.swift
//  Layman
//
//  Created by Harshit Kumar on 31/03/26.
//

import Foundation
import Combine
import SwiftUI

/// Manages the user's saved/bookmarked articles.
@MainActor
final class SavedViewModel: ObservableObject {

    // MARK: - Published State

    @Published var savedArticles: [Article] = []
    @Published var searchText: String = ""
    @Published var isLoading: Bool = false

    // MARK: - Computed

    /// Filters saved articles by search text (case-insensitive).
    var filteredArticles: [Article] {
        if searchText.isEmpty {
            return savedArticles
        }
        return savedArticles.filter {
            $0.laymanTitle.localizedCaseInsensitiveContains(searchText) ||
            $0.title.localizedCaseInsensitiveContains(searchText)
        }
    }

    // MARK: - Private

    private let supabase = SupabaseService.shared

    // MARK: - Init

    init() {
        Task {
            await fetchSaved()
        }
    }

    // MARK: - Fetch

    /// Fetch all saved articles from Supabase.
    func fetchSaved() async {
        isLoading = true
        defer { isLoading = false }

        do {
            savedArticles = try await supabase.fetchSavedArticles()
        } catch {
            print("⚠️ Failed to fetch saved articles: \(error.localizedDescription)")
            savedArticles = []
        }
    }

    // MARK: - Delete

    /// Remove an article from saved.
    func deleteArticle(_ article: Article) async {
        do {
            try await supabase.unsaveArticle(articleId: article.id)
            // Remove from local array immediately
            withAnimation {
                savedArticles.removeAll { $0.id == article.id }
            }
        } catch {
            print("⚠️ Failed to delete saved article: \(error.localizedDescription)")
        }
    }
}
