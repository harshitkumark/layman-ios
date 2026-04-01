//
//  Config.swift
//  Layman
//
//  Created by Harshit Kumar on 31/03/26.
//

import Foundation

/// Reads API keys from Secrets.plist bundled in the app.
///
/// ## Setup
/// 1. Make sure `Config/Secrets.plist` is added to the Xcode project
/// 2. Make sure it has Target Membership checked for Layman
/// 3. Add `Secrets.plist` to .gitignore so keys aren't committed
///
enum Config {

    // MARK: - Private: load the plist once

    private static let secrets: [String: Any] = {
        guard let url = Bundle.main.url(forResource: "Secrets", withExtension: "plist"),
              let data = try? Data(contentsOf: url),
              let dict = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any]
        else {
            #if DEBUG
            fatalError("⚠️ Secrets.plist not found. Make sure it's added to the Xcode project with Target Membership → Layman checked.")
            #else
            return [:]
            #endif
        }
        return dict
    }()

    // MARK: - Keys

    /// Supabase project URL.
    static var supabaseURL: String {
        value(for: "SUPABASE_URL")
    }

    /// Supabase anonymous (public) key.
    static var supabaseAnonKey: String {
        value(for: "SUPABASE_ANON_KEY")
    }

    /// NewsData.io API key.
    static var newsDataAPIKey: String {
        value(for: "NEWSDATA_API_KEY")
    }

    /// Google Gemini API key.
    static var geminiAPIKey: String {
        value(for: "GEMINI_API_KEY")
    }

    // MARK: - Private

    private static func value(for key: String) -> String {
        guard let value = secrets[key] as? String, !value.isEmpty else {
            #if DEBUG
            fatalError("⚠️ Missing key '\(key)' in Secrets.plist.")
            #else
            return ""
            #endif
        }
        return value
    }
}
