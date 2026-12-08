//
//  ShowDetailsView.swift
//  Viper-Demo
//
//  Created by Antonijo Bezmalinovic 2025-10-14.
//

import SwiftUI
import Kingfisher

struct ShowDetailsView: View {

    // MARK: - Public properties -

    @Bindable var presenter: ShowDetailsPresenter

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if case .loaded(let show, let reviews) = presenter.content {
                    ShowHeaderView(show: show)
                    ShowReviewsView(
                        reviews: reviews,
                        ratingSummary: presenter.ratingSummary
                    )
                    AddRatingButtonView(action: {})
                        .padding(.vertical, 30)
                }
            }
        }
        .overlay {
            switch presenter.content {
            case .loading:
                LoadingOverlayView()
            case .failed:
                ContentUnavailableView {
                    Label("Couldn't Load Show", systemImage: "exclamationmark.triangle")
                } actions: {
                    Button("Try Again", action: presenter.retry)
                }
            case .loaded:
                EmptyView()
            }
        }
        .padding(.horizontal, 16)
        .alert("Error", isPresented: $presenter.isShowingError, presenting: presenter.errorMessage) { _ in
            Button("OK", role: .cancel) {}
        } message: { message in
            Text(message)
        }
        .task(id: presenter.loadAttempt) {
            await presenter.loadDetails()
        }
    }
}

private struct AddRatingButtonView: View {

    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text("Write a review")
                .font(.system(size: 18, weight: .medium, design: .default))
                .foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity, idealHeight: 50)
        .background(Color(red: 82.0/255.0, green: 54.0/255.0, blue: 140.0/255.0))
        .clipShape(.rect(cornerRadius: 25))
    }
}

private struct ShowHeaderView: View {

    let show: Show

    var body: some View {
        VStack(spacing: 0) {
            ShowImageView(imageUrl: show.imageUrl, size: nil)
            Text(show.description ?? "")
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 20)
        }
    }
}

private struct ShowReviewsView: View {

    let reviews: [Review]
    let ratingSummary: ShowDetailsPresenter.RatingSummary?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Reviews")
                .font(.system(size: 25, weight: .bold, design: .default))
                .padding(.vertical, 20)

            if let ratingSummary {
                OverallReviewView(ratingSummary: ratingSummary)
                    .padding(.bottom, 20)
                VStack(spacing: 0) {
                    ForEach(reviews) { review in
                        ShowReviewView(review: review)
                            .padding(.bottom, 10)
                    }
                }
            } else {
                Text("No reviews yet.")
                    .font(.system(size: 14, weight: .medium, design: .default))
                    .foregroundStyle(.secondary)
            }
        }
    }

    struct OverallReviewView: View {

        let ratingSummary: ShowDetailsPresenter.RatingSummary

        var body: some View {
            VStack(alignment: .leading, spacing: 0) {
                Text(ratingSummary.title)
                    .font(.system(size: 14, weight: .medium, design: .default))
                    .padding(.bottom, 10)
                RatingView(rating: ratingSummary.stars)
            }
        }
    }

    struct ShowReviewView: View {

        let review: Review

        var body: some View {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 0) {
                    ShowImageView(
                        imageUrl: review.user.imageUrl,
                        size: CGSize(width: 50, height: 50),
                        placeholder: "profile_placeholder"
                    )
                        .padding(.trailing, 10)
                    VStack(alignment: .leading, spacing: 0) {
                        Text(review.user.email)
                            .font(.system(size: 12, weight: .regular))
                            .foregroundStyle(Color(uiColor: UIColor.lightGray))
                        RatingView(rating: review.rating)
                            .padding(.top, 10)
                    }
                }
                Text(review.comment)
                    .padding(.vertical, 10)
                Rectangle()
                    .frame(height: 1)
                    .foregroundStyle(Color(uiColor: UIColor.lightGray))
            }
        }
    }
}

private struct RatingView: View {

    let rating: Int

    var body: some View {
        HStack(spacing: 0) {
            ForEach(1..<6) {
                Image($0 <= rating ? "star_selected" : "star_unselected")
                    .frame(width: 20, height: 20)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(rating) out of 5 stars")
    }
}

private struct ShowImageView: View {

    let imageUrl: String?
    let size: CGSize?
    var placeholder = "show_placeholder"

    var body: some View {
        KFImage(URL(string: imageUrl ?? ""))
            .placeholder {
                Image(placeholder)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            }
            .resizable()
            .aspectRatio(1, contentMode: .fit)
            .clipShape(.rect(cornerRadius: size.map { $0.width / 2 } ?? 8))
            .frame(width: size?.width, height: size?.height)
            .accessibilityHidden(true)
    }
}

// MARK: - SwiftUI Previews

#if DEBUG

private struct PreviewShowDetailsInteractor: ShowDetailsInteractorInterface {

    let reviews: [Review]

    func getShowDetails(for showId: String) async throws -> Show {
        Show(
            id: showId,
            averageRating: 4.5,
            description: "A chemistry teacher turns to making methamphetamine.",
            imageUrl: nil,
            noOfReviews: reviews.count,
            title: "Breaking Bad"
        )
    }

    func getAllReviews(for showId: String) async throws -> [Review] {
        reviews
    }
}

@MainActor
private func makePreviewPresenter(reviews: [Review]) -> ShowDetailsPresenter {
    ShowDetailsPresenter(
        interactor: PreviewShowDetailsInteractor(reviews: reviews),
        wireframe: ShowDetailsWireframe.Navigator(navigation: AppNavigation(root: .home)),
        showId: "1"
    )
}

#Preview("With Reviews") {
    let user = User(email: "reviewer@example.com", id: "1", imageUrl: nil)
    NavigationStack {
        ShowDetailsView(presenter: makePreviewPresenter(reviews: [
            Review(id: "1", comment: "Loved it.", rating: 5, showId: 1, user: user),
            Review(id: "2", comment: "Slow start.", rating: 4, showId: 1, user: user)
        ]))
    }
}

#Preview("No Reviews") {
    NavigationStack {
        ShowDetailsView(presenter: makePreviewPresenter(reviews: []))
    }
}

#endif
