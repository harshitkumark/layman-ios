//
//  HomeView.swift
//  Layman
//
//  Created by Harshit Kumar on 31/03/26.
//

import SwiftUI

struct HomeView: View {

    @StateObject private var viewModel = HomeViewModel()
    @State private var showSearch = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color.screenBackground
                    .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {

                        // ── Custom Header ──
                        header

                        // ── Search Bar (toggled) ──
                        if showSearch {
                            searchBar
                                .transition(.move(edge: .top).combined(with: .opacity))
                        }

                        // ── Loading / Error / Content ──
                        if viewModel.isLoading {
                            loadingView
                        } else if !viewModel.errorMessage.isEmpty {
                            errorView
                        } else {
                            // ── Featured Carousel ──
                            if !viewModel.featuredArticles.isEmpty {
                                FeaturedCarousel(articles: viewModel.featuredArticles)
                                    .padding(.horizontal, 16)
                            }

                            // ── Today's Picks ──
                            todaysPicksSection
                        }

                        Spacer(minLength: 20)
                    }
                }
            }
            .navigationBarHidden(true)
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Text("Layman")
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
        .padding(.top, 8)
    }

    // MARK: - Search Bar

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(Color.secondaryText)
                .font(.system(size: 15))

            TextField("Search articles...", text: $viewModel.searchText)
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

    // MARK: - Today's Picks

    private var todaysPicksSection: some View {
        VStack(spacing: 8) {
            // Section header
            HStack {
                Text("Today's Picks")
                    .font(.title3)
                    .bold()
                    .foregroundColor(Color.primaryText)

                Spacer()

                Button("View All") {}
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(Color.accentOrange)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 4)

            // Article list — cards with spacing
            LazyVStack(spacing: 0) {
                ForEach(viewModel.filteredPicks) { article in
                    NavigationLink(destination: ArticleDetailView(article: article)) {
                        ArticleRow(article: article)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Loading

    private var loadingView: some View {
        VStack(spacing: 16) {
            Spacer().frame(height: 80)
            ProgressView()
                .scaleEffect(1.2)
                .tint(Color.accentOrange)
            Text("Fetching latest news...")
                .font(.subheadline)
                .foregroundColor(Color.secondaryText)
        }
    }

    // MARK: - Error

    private var errorView: some View {
        VStack(spacing: 16) {
            Spacer().frame(height: 60)

            Image(systemName: "wifi.slash")
                .font(.system(size: 40))
                .foregroundColor(Color.secondaryText)

            Text(viewModel.errorMessage)
                .font(.subheadline)
                .foregroundColor(Color.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            Button {
                Task { await viewModel.fetchArticles() }
            } label: {
                Text("Try Again")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 10)
                    .background(Color.accentOrange)
                    .cornerRadius(10)
            }
        }
    }
}

#Preview {
    HomeView()
}
