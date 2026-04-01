//
//  ContentCard.swift
//  Layman
//
//  Created by Harshit Kumar on 31/03/26.
//

import SwiftUI

/// A single summary card displaying one chunk of the layman summary.
struct ContentCard: View {

    let text: String

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.cardBackground)

            Text(text)
                .font(.system(size: 14))
                .foregroundColor(Color.primaryText)
                .lineSpacing(5)
                .multilineTextAlignment(.leading)
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .frame(height: 192)
        .padding(.horizontal, 16)
    }
}

#Preview {
    ContentCard(text: "Apple just announced their latest set of developer tools that make building apps faster than ever. The new Xcode update includes AI-powered code completion and real-time previews.")
        .background(Color.screenBackground)
}
