//
//  NewsService.swift
//  Layman
//
//  Created by Harshit Kumar on 31/03/26.
//

import Foundation

// MARK: - NewsData.io API Response Models

/// Top-level response from NewsData.io `/api/1/news`.
struct NewsDataResponse: Decodable {
    let status: String?
    let totalResults: Int?
    let results: [NewsDataArticle]?
    let nextPage: String?

    enum CodingKeys: String, CodingKey {
        case status
        case totalResults
        case results
        case nextPage
    }
}

/// A single article from the NewsData.io response.
struct NewsDataArticle: Decodable {
    let articleId: String?
    let title: String?
    let description: String?
    let imageUrl: String?
    let link: String?
    let pubDate: String?
    let sourceName: String?

    enum CodingKeys: String, CodingKey {
        case articleId = "article_id"
        case title
        case description
        case imageUrl = "image_url"
        case link
        case pubDate = "pubDate"
        case sourceName = "source_name"
    }
}

// MARK: - NewsService

/// Fetches news from NewsData.io and transforms into Layman `Article` models.
enum NewsService {

    private static let baseURL = "https://newsdata.io/api/1/news"

    /// Fetch articles from NewsData.io, rewrite headlines, split summaries.
    static func fetchArticles() async throws -> [Article] {
        let apiKey = Config.newsDataAPIKey

        var components = URLComponents(string: baseURL)!
        components.queryItems = [
            URLQueryItem(name: "apikey", value: apiKey),
            URLQueryItem(name: "category", value: "business,technology"),
            URLQueryItem(name: "language", value: "en"),
            URLQueryItem(name: "size", value: "10")
        ]

        guard let url = components.url else {
            throw NewsServiceError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw NewsServiceError.serverError
        }

        let decoded = try JSONDecoder().decode(NewsDataResponse.self, from: data)

        guard let results = decoded.results, !results.isEmpty else {
            throw NewsServiceError.noResults
        }

        // Transform each raw article into our Article model
        return results.compactMap { raw in
            guard let id = raw.articleId,
                  let title = raw.title,
                  !title.isEmpty else {
                return nil
            }

            let description = raw.description ?? ""
            let laymanTitle = rewriteTitle(title)
            let laymanSummary = splitIntoSummaryCards(description)

            return Article(
                id: id,
                title: title,
                laymanTitle: laymanTitle,
                description: description,
                laymanSummary: laymanSummary,
                imageURL: raw.imageUrl,
                sourceURL: raw.link ?? "",
                publishedAt: raw.pubDate ?? ""
            )
        }
    }

    // MARK: - Title Rewriting (max 52 chars, casual tone)

    /// Makes the headline casual and caps it at 52 characters.
    static func rewriteTitle(_ title: String) -> String {
        var casual = title

        // Casual word replacements
        let replacements: [(String, String)] = [
            ("announces", "just dropped"),
            ("announced", "just dropped"),
            ("launches", "just launched"),
            ("launched", "just launched"),
            ("raises", "raised"),
            ("unveils", "reveals"),
            ("unveiled", "revealed"),
            ("acquires", "just bought"),
            ("acquired", "just bought"),
            ("reports", "says"),
            ("reported", "says"),
            ("according to", "per"),
            ("significant", "big"),
            ("approximately", "about"),
            ("implementation", "rollout"),
            ("demonstrates", "shows off"),
        ]

        for (formal, informal) in replacements {
            casual = casual.replacingOccurrences(
                of: formal,
                with: informal,
                options: .caseInsensitive
            )
        }

        // Truncate to 52 chars at last word boundary
        if casual.count > 52 {
            let trimmed = String(casual.prefix(52))
            if let lastSpace = trimmed.lastIndex(of: " ") {
                casual = String(trimmed[trimmed.startIndex..<lastSpace]) + "..."
            } else {
                casual = trimmed + "..."
            }
        }

        return casual
    }

    // MARK: - Summary Splitting (3 cards, 28-35 words each)

    /// Splits a description into exactly 3 summary cards.
    static func splitIntoSummaryCards(_ text: String) -> [String] {
        guard !text.isEmpty else {
            return [
                "This article doesn't have a detailed description available right now.",
                "Check out the full article by tapping the link icon above for more info.",
                "Stay tuned for more updates on this topic in your Layman feed."
            ]
        }

        // Split into sentences
        var sentences: [String] = []
        text.enumerateSubstrings(in: text.startIndex..., options: .bySentences) { substring, _, _, _ in
            if let sentence = substring?.trimmingCharacters(in: .whitespacesAndNewlines),
               !sentence.isEmpty {
                sentences.append(sentence)
            }
        }

        // If too few sentences, split by words instead
        if sentences.count < 3 {
            let words = text.split(separator: " ").map(String.init)
            let chunkSize = max(words.count / 3, 1)
            var cards: [String] = []
            for i in 0..<3 {
                let start = i * chunkSize
                let end = (i == 2) ? words.count : min(start + chunkSize, words.count)
                if start < words.count {
                    cards.append(words[start..<end].joined(separator: " "))
                }
            }
            // Pad to 3 if needed
            while cards.count < 3 {
                cards.append("More details are available in the full article.")
            }
            return cards.map { trimToWordCount($0, min: 28, max: 35) }
        }

        // Group sentences into 3 roughly equal groups
        let groupSize = max(sentences.count / 3, 1)
        var cards: [String] = []
        for i in 0..<3 {
            let start = i * groupSize
            let end = (i == 2) ? sentences.count : min(start + groupSize, sentences.count)
            if start < sentences.count {
                let group = sentences[start..<end].joined(separator: " ")
                cards.append(group)
            }
        }

        while cards.count < 3 {
            cards.append("More details are available in the full article.")
        }

        return cards.map { trimToWordCount($0, min: 28, max: 35) }
    }

    /// Trims or pads text to fit within a word count range.
    private static func trimToWordCount(_ text: String, min minWords: Int, max maxWords: Int) -> String {
        let words = text.split(separator: " ").map(String.init)

        if words.count > maxWords {
            return words.prefix(maxWords).joined(separator: " ") + "..."
        }

        if words.count < minWords {
            // Pad with filler to reach minimum (won't be perfect but ensures card has content)
            var padded = words
            let fillers = ["This", "is", "an", "important", "topic", "to", "follow", "for", "more", "updates", "and", "details", "about", "this", "story."]
            var fillerIndex = 0
            while padded.count < minWords && fillerIndex < fillers.count {
                padded.append(fillers[fillerIndex])
                fillerIndex += 1
            }
            return padded.joined(separator: " ")
        }

        return text
    }
}

// MARK: - Errors

enum NewsServiceError: LocalizedError {
    case invalidURL
    case serverError
    case noResults

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid API URL."
        case .serverError:
            return "Could not reach news server. Check your internet connection."
        case .noResults:
            return "No articles found right now. Try again later."
        }
    }
}
