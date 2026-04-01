//
//  ChatViewModel.swift
//  Layman
//
//  Created by Harshit Kumar on 31/03/26.
//

import Foundation
import Combine
import SwiftUI

/// Drives the "Ask Layman" chat screen for a specific article.
@MainActor
final class ChatViewModel: ObservableObject {

    // MARK: - Published State

    @Published var messages: [ChatMessage] = []
    @Published var suggestions: [String] = []
    @Published var inputText: String = ""
    @Published var isLoading: Bool = false

    // MARK: - Private

    let article: Article

    /// Combined article context sent to Gemini with every question.
    var articleContext: String {
        let summaries = article.laymanSummary.joined(separator: " ")
        return "\(article.title). \(summaries)"
    }

    // MARK: - Init

    init(article: Article) {
        self.article = article
    }

    // MARK: - Lifecycle

    /// Called when the chat view appears.
    func onAppear() async {
        // Add welcome message
        let welcome = ChatMessage(
            text: "Hi, I'm Layman! 👋 What can I answer for you about this article?",
            isUser: false
        )
        messages.append(welcome)

        // Generate AI suggestions
        do {
            let result = try await GeminiService.generateSuggestions(articleContext: articleContext)
            suggestions = result
        } catch {
            suggestions = [
                "What does this mean for me?",
                "Why is this important?",
                "What happens next?"
            ]
        }
    }

    // MARK: - Send Message

    /// Send a question (from text input or suggestion tap).
    func sendMessage(_ text: String) async {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        // Clear input + suggestions
        inputText = ""
        suggestions = []

        // Add user message
        let userMsg = ChatMessage(text: trimmed, isUser: true)
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            messages.append(userMsg)
        }

        // Call Gemini
        isLoading = true
        defer { isLoading = false }

        do {
            let response = try await GeminiService.ask(
                question: trimmed,
                articleContext: articleContext
            )
            let botMsg = ChatMessage(text: response, isUser: false)
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                messages.append(botMsg)
            }
        } catch {
            let errorMsg = ChatMessage(
                text: "Oops, something went wrong. Try asking again!",
                isUser: false
            )
            withAnimation {
                messages.append(errorMsg)
            }
        }
    }
}
