//
//  ArticleViewModel.swift
//  Layman
//
//  Created by Harshit Kumar on 31/03/26.
//

import Foundation
import Combine
import SwiftUI

/// Manages save/unsave state for a single article.
@MainActor
final class ArticleViewModel: ObservableObject {

    @Published var isSaved: Bool = false

    private let supabase = SupabaseService.shared

    /// Check whether this article is already bookmarked.
    func checkIfSaved(articleId: String) async {
        do {
            isSaved = try await supabase.isArticleSaved(articleId: articleId)
        } catch {
            isSaved = false
        }
    }

    /// Toggle save/unsave and update Supabase.
    func toggleSave(article: Article) async {
        do {
            if isSaved {
                try await supabase.unsaveArticle(articleId: article.id)
                isSaved = false
            } else {
                try await supabase.saveArticle(article)
                isSaved = true
            }
        } catch {
            // Revert on error
            print("⚠️ Save toggle failed: \(error.localizedDescription)")
        }
    }
}
