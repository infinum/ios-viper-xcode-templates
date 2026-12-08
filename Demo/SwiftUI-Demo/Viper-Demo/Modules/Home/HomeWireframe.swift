//
//  HomeWireframe.swift
//  Viper-Demo
//
//  Created by Hrvoje Hrvoić on 2025-09-03.
//

import SwiftUI

/// Home Wireframe
/// Assembles the Home module and registers its destinations.
/// Navigation actions go through `Navigator`.
struct HomeWireframe: View {

    private let navigation: AppNavigation
    @State private var presenter: HomePresenter

    init(navigation: AppNavigation) {
        self.navigation = navigation
        _presenter = State(initialValue: HomePresenter(
            interactor: HomeInteractor(),
            wireframe: Navigator(navigation: navigation)
        ))
    }

    var body: some View {
        HomeView(presenter: presenter)
            .navigationDestination(for: HomeDestination.self) { destination in
                switch destination {
                case .showDetails(let id):
                    ShowDetailsWireframe(navigation: navigation, showId: id)
                }
            }
    }
}

// MARK: - HomeWireframeInterface Implementation

extension HomeWireframe {

    @MainActor
    struct Navigator: HomeWireframeInterface {

        let navigation: AppNavigation

        func navigateToLogin() {
            navigation.setRoot(.login)
        }

        func navigateToShowDetails(id: String) {
            navigation.push(HomeDestination.showDetails(id: id))
        }
    }
}
