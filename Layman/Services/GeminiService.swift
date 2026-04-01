//
//  GeminiService.swift
//  Layman
//
//  Created by Harshit Kumar on 31/03/26.
//

import Foundation

// MARK: - Gemini API Request/Response Models

private struct GeminiRequest: Encodable {
    let systemInstruction: GeminiContent?
    let contents: [GeminiContent]

    enum CodingKeys: String, CodingKey {
        case systemInstruction = "system_instruction"
        case contents
    }
}

private struct GeminiContent: Codable {
    let parts: [GeminiPart]
}

private struct GeminiPart: Codable {
    let text: String
}

private struct GeminiResponse: Decodable {
    let candidates: [GeminiCandidate]?
}

private struct GeminiCandidate: Decodable {
    let content: GeminiContent?
}

// MARK: - GeminiService

enum GeminiService {

    private static let models = [
        "gemini-2.5-flash",
        "gemini-2.0-flash",
        "gemini-2.0-flash-lite"
    ]

    private static let systemPrompt = """
    You are Layman, a friendly news assistant. Answer in 1-2 sentences max. \
    Use very simple everyday language. No jargon. Be conversational.
    """

    /// Ask Gemini a question about an article.
    static func ask(question: String, articleContext: String) async throws -> String {
        let prompt = "Article context: \(articleContext)\n\nQuestion: \(question)"

        let requestBody = GeminiRequest(
            systemInstruction: GeminiContent(parts: [GeminiPart(text: systemPrompt)]),
            contents: [GeminiContent(parts: [GeminiPart(text: prompt)])]
        )

        return try await sendRequest(body: requestBody)
    }

    /// Generate 3 curiosity questions from article context.
    static func generateSuggestions(articleContext: String) async throws -> [String] {
        let prompt = """
        Given this article: \(articleContext)
        
        Generate exactly 3 short curiosity questions a reader might ask. \
        Return only a JSON array of 3 strings, nothing else. \
        Example: ["Question 1?", "Question 2?", "Question 3?"]
        """

        let requestBody = GeminiRequest(
            systemInstruction: nil,
            contents: [GeminiContent(parts: [GeminiPart(text: prompt)])]
        )

        let responseText = try await sendRequest(body: requestBody)

        // Parse JSON array from response
        return parseSuggestions(responseText)
    }

    // MARK: - Private Helpers

    private static func sendRequest(body: GeminiRequest) async throws -> String {
        let apiKey = Config.geminiAPIKey

        // Try each model until one works (each has its own quota)
        for model in models {
            let urlString = "https://generativelanguage.googleapis.com/v1beta/models/\(model):generateContent"

            guard var components = URLComponents(string: urlString) else { continue }
            components.queryItems = [URLQueryItem(name: "key", value: apiKey)]
            guard let url = components.url else { continue }

            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONEncoder().encode(body)

            let (data, response) = try await URLSession.shared.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse else { continue }

            // Rate limited → try next model
            if httpResponse.statusCode == 429 {
                print("⏳ Model \(model) rate-limited, trying next...")
                continue
            }

            if !(200...299).contains(httpResponse.statusCode) {
                let errorBody = String(data: data, encoding: .utf8) ?? "No body"
                print("⚠️ Gemini API error (\(httpResponse.statusCode)) with \(model): \(errorBody)")
                continue
            }

            let geminiResponse = try JSONDecoder().decode(GeminiResponse.self, from: data)

            guard let text = geminiResponse.candidates?.first?.content?.parts.first?.text else {
                continue
            }

            print("✅ Gemini responded via \(model)")
            return text.trimmingCharacters(in: .whitespacesAndNewlines)
        }

        // All models exhausted — wait and retry once
        print("⏳ All models rate-limited. Waiting 25s and retrying...")
        try await Task.sleep(nanoseconds: 25_000_000_000)

        // One final retry with the first model
        let urlString = "https://generativelanguage.googleapis.com/v1beta/models/\(models[0]):generateContent"
        guard var components = URLComponents(string: urlString) else { throw GeminiError.invalidURL }
        components.queryItems = [URLQueryItem(name: "key", value: apiKey)]
        guard let url = components.url else { throw GeminiError.invalidURL }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(body)

        let (data, _) = try await URLSession.shared.data(for: request)
        let geminiResponse = try JSONDecoder().decode(GeminiResponse.self, from: data)

        guard let text = geminiResponse.candidates?.first?.content?.parts.first?.text else {
            throw GeminiError.rateLimited
        }

        return text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Try to extract a JSON array of strings from Gemini's text response.
    private static func parseSuggestions(_ text: String) -> [String] {
        // Try to find JSON array in the response
        let cleaned = text
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        if let data = cleaned.data(using: .utf8),
           let array = try? JSONDecoder().decode([String].self, from: data) {
            return Array(array.prefix(3))
        }

        // Fallback: provide default suggestions
        return [
            "What does this mean for everyday people?",
            "Why is this important right now?",
            "What could happen next?"
        ]
    }
}

// MARK: - Errors

enum GeminiError: LocalizedError {
    case invalidURL
    case serverError
    case noResponse
    case rateLimited

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid Gemini API URL."
        case .serverError:
            return "Could not reach Gemini. Try again."
        case .noResponse:
            return "Gemini didn't return a response."
        case .rateLimited:
            return "AI is busy right now. Please try again in a moment."
        }
    }
}
