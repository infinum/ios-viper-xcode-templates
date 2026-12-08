//
//  HomeView.swift
//  Viper-Demo
//
//  Created by Hrvoje Hrvoić on 2025-09-03.
//

import SwiftUI
import Kingfisher

/// Home View
/// The main home interface displaying list of TV shows
struct HomeView: View {

    @Bindable var presenter: HomePresenter

    // MARK: - Body

    var body: some View {
        ZStack {
            switch presenter.content {
            case .loading:
                ProgressView("Loading shows...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color(.systemBackground).opacity(0.8))
            case .loaded(let shows) where shows.isEmpty:
                EmptyStateView()
            case .loaded(let shows):
                ShowsListView(
                    shows: shows,
                    onShowSelected: presenter.selectShow
                )
            case .failed:
                FailedStateView(onRetry: presenter.retry)
            }
        }
        .navigationTitle("Shows")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                LogoutButtonView(onLogout: presenter.logout)
            }
        }
        .alert("Error", isPresented: $presenter.isShowingError, presenting: presenter.errorMessage) { _ in
            Button("OK", role: .cancel) {}
        } message: { message in
            Text(message)
        }
        .task(id: presenter.loadAttempt) {
            await presenter.loadShows()
        }
    }
}

// MARK: - Shows List View

private struct ShowsListView: View {

    let shows: [Show]
    let onShowSelected: (Show) -> Void

    var body: some View {
        List(shows, id: \.id) { show in
            ShowRowView(
                show: show,
                onTap: { onShowSelected(show) }
            )
            .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16))
            .alignmentGuide(.listRowSeparatorLeading) { _ in 0 }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Color(.systemBackground))
    }
}

// MARK: - Show Row View

private struct ShowRowView: View {

    let show: Show
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 20) {
                ShowImageView(imageUrl: show.imageUrl)
                ShowItemDetailsView(title: show.title)
                Spacer()
            }
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Show Image View

private struct ShowImageView: View {

    let imageUrl: String?

    var body: some View {
        KFImage(URL(string: imageUrl ?? ""))
            .placeholder {
                Image("show_placeholder")
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            }
            .resizable()
            .aspectRatio(contentMode: .fill)
            .frame(width: 64, height: 90)
            .clipShape(.rect(cornerRadius: 8))
            .accessibilityHidden(true)
    }
}

// MARK: - Show Details View

private struct ShowItemDetailsView: View {

    let title: String

    var body: some View {
        Text(title)
            .font(.system(size: 17, weight: .medium))
            .foregroundStyle(.primary)
            .multilineTextAlignment(.leading)
            .lineLimit(2)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Logout Button View

private struct LogoutButtonView: View {

    let onLogout: () -> Void

    var body: some View {
        Button("Logout") {
            onLogout()
        }
        .foregroundStyle(.blue)
        .font(.system(size: 17))
    }
}

// MARK: - Empty State View

private struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "tv")
                .font(.system(size: 64))
                .foregroundStyle(.gray)
                .accessibilityHidden(true)

            Text("No Shows Available")
                .font(.title2)
                .fontWeight(.medium)
                .foregroundStyle(.primary)

            Text("Check back later for new content")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}

// MARK: - Failed State View

private struct FailedStateView: View {

    let onRetry: () -> Void

    var body: some View {
        ContentUnavailableView {
            Label("Couldn't Load Shows", systemImage: "exclamationmark.triangle")
        } actions: {
            Button("Try Again", action: onRetry)
        }
    }
}

// MARK: - SwiftUI Previews

#if DEBUG

private struct PreviewHomeInteractor: HomeInteractorInterface {

    enum Outcome {
        case shows([Show])
        case failure
        case pending
    }

    struct LoadFailed: LocalizedError {
        var errorDescription: String? { "The shows could not be loaded." }
    }

    let outcome: Outcome

    func getShows() async throws -> [Show] {
        switch outcome {
        case .shows(let shows):
            return shows
        case .failure:
            throw LoadFailed()
        case .pending:
            try await Task.sleep(for: .seconds(3600))
            throw CancellationError()
        }
    }

    func logout() {}
}

@MainActor
private func makePreviewPresenter(outcome: PreviewHomeInteractor.Outcome) -> HomePresenter {
    HomePresenter(
        interactor: PreviewHomeInteractor(outcome: outcome),
        wireframe: HomeWireframe.Navigator(navigation: AppNavigation(root: .home))
    )
}

#Preview("With Shows") {
    NavigationStack {
        HomeView(presenter: makePreviewPresenter(outcome: .shows([
            Show(id: "1", averageRating: 4.5, description: "Great show", imageUrl: nil, noOfReviews: 100, title: "Breaking Bad"),
            Show(id: "2", averageRating: 4.2, description: "Another great show", imageUrl: nil, noOfReviews: 85, title: "Game of Thrones")
        ])))
    }
}

#Preview("Loading State") {
    NavigationStack {
        HomeView(presenter: makePreviewPresenter(outcome: .pending))
    }
}

#Preview("Empty State") {
    NavigationStack {
        HomeView(presenter: makePreviewPresenter(outcome: .shows([])))
    }
}

#Preview("Failed State") {
    NavigationStack {
        HomeView(presenter: makePreviewPresenter(outcome: .failure))
    }
}

#endif
