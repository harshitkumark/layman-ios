//
//  ChatMessage.swift
//  Layman
//
//  Created by Harshit Kumar on 31/03/26.
//

import Foundation

/// A single message in the Ask Layman chat conversation.
struct ChatMessage: Identifiable {
    /// Unique identifier for SwiftUI list diffing.
    let id: UUID

    /// The message body text.
    let text: String

    /// `true` if the message was sent by the user; `false` for bot replies.
    let isUser: Bool

    /// When the message was created.
    let timestamp: Date

    init(id: UUID = UUID(), text: String, isUser: Bool, timestamp: Date = .now) {
        self.id = id
        self.text = text
        self.isUser = isUser
        self.timestamp = timestamp
    }
}
