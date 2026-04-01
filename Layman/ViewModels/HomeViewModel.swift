//
//  HomeViewModel.swift
//  Layman
//
//  Created by Harshit Kumar on 31/03/26.
//

import Foundation
import Combine
import SwiftUI

/// Drives the Home screen — fetches articles and splits them into
/// featured carousel items and today's picks.
@MainActor
final class HomeViewModel: ObservableObject {

    // MARK: - Published State

    /// First 5 articles shown in the featured carousel.
    @Published var featuredArticles: [Article] = []

    /// Remaining articles shown in the "Today's Picks" list.
    @Published var todaysPicks: [Article] = []

    /// True while the initial fetch is in progress.
    @Published var isLoading: Bool = false

    /// Human-readable error message (empty = no error).
    @Published var errorMessage: String = ""

    /// Bound to the search bar text field.
    @Published var searchText: String = ""

    // MARK: - Computed

    /// Filters today's picks by the search text (case-insensitive).
    var filteredPicks: [Article] {
        if searchText.isEmpty {
            return todaysPicks
        }
        return todaysPicks.filter {
            $0.laymanTitle.localizedCaseInsensitiveContains(searchText) ||
            $0.title.localizedCaseInsensitiveContains(searchText)
        }
    }

    // MARK: - Init

    init() {
        Task {
            await fetchArticles()
        }
    }

    // MARK: - Fetch

    /// Calls NewsService, splits results into featured + picks.
    func fetchArticles() async {
        isLoading = true
        errorMessage = ""
        defer { isLoading = false }

        do {
            let articles = try await NewsService.fetchArticles()

            if articles.count > 5 {
                featuredArticles = Array(articles.prefix(5))
                todaysPicks = Array(articles.dropFirst(5))
            } else {
                featuredArticles = articles
                todaysPicks = []
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
