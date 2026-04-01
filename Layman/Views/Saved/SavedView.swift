//
//  SavedView.swift
//  Layman
//
//  Created by Harshit Kumar on 31/03/26.
//

import SwiftUI

struct SavedView: View {

    @StateObject private var viewModel = SavedViewModel()
    @State private var showSearch = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color.screenBackground
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    // ── Header ──
                    header

                    // ── Search Bar ──
                    if showSearch {
                        searchBar
                            .transition(.move(edge: .top).combined(with: .opacity))
                            .padding(.top, 8)
                    }

                    // ── Content ──
                    if viewModel.isLoading {
                        Spacer()
                        ProgressView()
                            .scaleEffect(1.2)
                            .tint(Color.accentOrange)
                        Spacer()
                    } else if viewModel.savedArticles.isEmpty {
                        emptyState
                    } else {
                        articleList
                    }
                }
            }
            .navigationBarHidden(true)
            .onAppear {
                Task {
                    await viewModel.fetchSaved()
                }
            }
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Text("Saved")
                .font(.title2)
                .bold()
                .foregroundColor(Color.primaryText)

            Spacer()

            Button {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                    showSearch.toggle()
                }
            } label: {
                Image(systemName: showSearch ? "xmark" : "magnifyingglass")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(Color.primaryText)
                    .frame(width: 36, height: 36)
                    .background(Color.cardBackground)
                    .clipShape(Circle())
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
    }

    // MARK: - Search Bar

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(Color.secondaryText)
                .font(.system(size: 15))

            TextField("Search saved articles...", text: $viewModel.searchText)
                .font(.subheadline)
                .foregroundColor(Color.primaryText)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
        }
        .padding(.horizontal, 14)
        .frame(height: 44)
        .background(Color.cardBackground)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.borderDivider, lineWidth: 1)
        )
        .padding(.horizontal, 16)
    }

    // MARK: - Article List

    private var articleList: some View {
        List {
            ForEach(viewModel.filteredArticles) { article in
                NavigationLink(destination: ArticleDetailView(article: article)) {
                    ArticleRow(article: article)
                }
                .listRowInsets(EdgeInsets())
                .listRowSeparator(.hidden)
                .listRowBackground(Color.screenBackground)
            }
            .onDelete { indexSet in
                Task {
                    for index in indexSet {
                        let article = viewModel.filteredArticles[index]
                        await viewModel.deleteArticle(article)
                    }
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()

            Image(systemName: "bookmark")
                .font(.system(size: 48))
                .foregroundColor(Color.secondaryText.opacity(0.4))

            Text("Nothing saved yet")
                .font(.headline)
                .foregroundColor(Color.secondaryText)

            Text("Tap the bookmark icon on any article to save it here.")
                .font(.subheadline)
                .foregroundColor(Color.secondaryText.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            Spacer()
        }
    }
}

#Preview {
    SavedView()
}
