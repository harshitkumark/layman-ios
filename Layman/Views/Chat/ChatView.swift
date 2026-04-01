//
//  ChatView.swift
//  Layman
//
//  Created by Harshit Kumar on 31/03/26.
//

import SwiftUI

struct ChatView: View {

    @StateObject private var viewModel: ChatViewModel
    @StateObject private var speechRecognizer = SpeechRecognizer()
    @Environment(\.dismiss) private var dismiss

    init(article: Article) {
        _viewModel = StateObject(wrappedValue: ChatViewModel(article: article))
    }

    var body: some View {
        VStack(spacing: 0) {
            // ── 1. Header ──
            chatHeader

            Divider().foregroundColor(Color.borderDivider)

            // ── 2. Messages ──
            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 12) {
                        ForEach(viewModel.messages) { message in
                            MessageBubble(message: message)
                                .id(message.id)
                                .transition(.asymmetric(
                                    insertion: .move(edge: .bottom).combined(with: .opacity),
                                    removal: .opacity
                                ))
                        }

                        // Suggestion chips (vertical, full-width)
                        if !viewModel.suggestions.isEmpty && viewModel.messages.count == 1 {
                            suggestionsSection
                        }

                        // Loading indicator
                        if viewModel.isLoading {
                            HStack {
                                typingIndicator
                                Spacer()
                            }
                            .padding(.horizontal, 16)
                            .transition(.asymmetric(
                                insertion: .move(edge: .bottom).combined(with: .opacity),
                                removal: .opacity
                            ))
                        }
                    }
                    .padding(.vertical, 16)
                    .animation(.spring(response: 0.4, dampingFraction: 0.8), value: viewModel.messages.count)
                }
                .onChange(of: viewModel.messages.count) { _ in
                    if let lastId = viewModel.messages.last?.id {
                        withAnimation {
                            proxy.scrollTo(lastId, anchor: .bottom)
                        }
                    }
                }
            }
        }
        // ── 3. Input Bar ──
        .safeAreaInset(edge: .bottom) {
            inputBar
        }
        .background(Color.screenBackground)
        .task {
            await viewModel.onAppear()
        }
        .onChange(of: speechRecognizer.transcript) { newValue in
            if !newValue.isEmpty {
                viewModel.inputText = newValue
            }
        }
    }

    // MARK: - Header

    private var chatHeader: some View {
        HStack {
            Spacer()

            Text("Ask Layman")
                .font(.headline)
                .foregroundColor(Color.primaryText)

            Spacer()

            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Color.secondaryText)
                    .frame(width: 30, height: 30)
                    .background(Color.cardBackground)
                    .clipShape(Circle())
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    // MARK: - Suggestions (vertical full-width pills)

    private var suggestionsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Question Suggestions:")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(Color.primaryText)
                .padding(.horizontal, 16)

            VStack(spacing: 8) {
                ForEach(viewModel.suggestions, id: \.self) { suggestion in
                    Button {
                        Task {
                            HapticManager.light()
                            await viewModel.sendMessage(suggestion)
                        }
                    } label: {
                        Text(suggestion)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 14)
                            .background(
                                Capsule()
                                    .fill(Color.accentOrange)
                            )
                    }
                }
            }
            .padding(.horizontal, 16)
        }
        .transition(.opacity)
    }

    // MARK: - Typing indicator

    private var typingIndicator: some View {
        HStack(spacing: 4) {
            // Avatar
            botAvatar

            HStack(spacing: 5) {
                ForEach(0..<3, id: \.self) { i in
                    TypingDot(delay: Double(i) * 0.2)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(Color.botBubble)
            .cornerRadius(16)
        }
    }

    // MARK: - Bot Avatar (sparkle icon)

    private var botAvatar: some View {
        Circle()
            .fill(Color.accentOrange)
            .frame(width: 32, height: 32)
            .overlay(
                Image(systemName: "sparkles")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white)
            )
    }

    // MARK: - Input Bar

    private var inputBar: some View {
        HStack(spacing: 10) {
            ZStack(alignment: .leading) {
                if viewModel.inputText.isEmpty {
                    Text("Type your question...")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                TextField("", text: $viewModel.inputText)
                    .font(.subheadline)
                    .foregroundColor(Color.primaryText)
                    .textFieldStyle(.plain)
                    .tint(Color.accentOrange)
            }

            // Mic button — functional voice input
            Button {
                speechRecognizer.toggleRecording()
            } label: {
                Image(systemName: speechRecognizer.isRecording ? "mic.fill" : "mic")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(speechRecognizer.isRecording ? Color.accentOrange : Color.secondaryText)
                    .scaleEffect(speechRecognizer.isRecording ? 1.2 : 1.0)
                    .animation(.easeInOut(duration: 0.2), value: speechRecognizer.isRecording)
            }

            // Send button (paper plane)
            Button {
                HapticManager.medium()
                Task {
                    await viewModel.sendMessage(viewModel.inputText)
                }
            } label: {
                Image(systemName: "paperplane.fill")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 36, height: 36)
                    .background(
                        viewModel.inputText.trimmingCharacters(in: .whitespaces).isEmpty
                        ? Color.secondaryText.opacity(0.4)
                        : Color.accentOrange
                    )
                    .clipShape(Circle())
            }
            .disabled(viewModel.inputText.trimmingCharacters(in: .whitespaces).isEmpty)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color.borderDivider, lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.04), radius: 4, y: -1)
        )
        .padding(.horizontal, 12)
        .padding(.bottom, 4)
    }
}

// MARK: - Typing Dot Animation

private struct TypingDot: View {
    let delay: Double
    @State private var animating = false

    var body: some View {
        Circle()
            .fill(Color.secondaryText.opacity(0.5))
            .frame(width: 6, height: 6)
            .offset(y: animating ? -4 : 0)
            .onAppear {
                withAnimation(
                    .easeInOut(duration: 0.5)
                    .repeatForever(autoreverses: true)
                    .delay(delay)
                ) {
                    animating = true
                }
            }
    }
}

// MARK: - Message Bubble

private struct MessageBubble: View {

    let message: ChatMessage

    var body: some View {
        if message.isUser {
            // User bubble — right aligned
            HStack {
                Spacer(minLength: 60)

                Text(message.text)
                    .font(.subheadline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(Color.accentOrange)
                    .cornerRadius(16)
                    .frame(maxWidth: 280, alignment: .trailing)
            }
            .padding(.horizontal, 16)
        } else {
            // Bot bubble — left aligned with sparkle avatar
            HStack(alignment: .top, spacing: 8) {
                // Sparkle avatar
                Circle()
                    .fill(Color.accentOrange)
                    .frame(width: 32, height: 32)
                    .overlay(
                        Image(systemName: "sparkles")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                    )

                Text(message.text)
                    .font(.subheadline)
                    .foregroundColor(Color.primaryText)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(Color.botBubble)
                    .cornerRadius(16)
                    .frame(maxWidth: 280, alignment: .leading)

                Spacer(minLength: 60)
            }
            .padding(.horizontal, 16)
        }
    }
}

#Preview {
    ChatView(article: Article(
        id: "1", title: "Apple Announces New Tools",
        laymanTitle: "Apple just dropped new dev tools",
        description: "Description",
        laymanSummary: ["Summary 1.", "Summary 2.", "Summary 3."],
        imageURL: nil, sourceURL: "https://apple.com",
        publishedAt: "2026-03-31"
    ))
}
