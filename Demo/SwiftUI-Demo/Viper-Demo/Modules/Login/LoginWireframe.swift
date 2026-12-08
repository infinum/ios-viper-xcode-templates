//
//  LoginWireframe.swift
//  Viper-Demo
//
//  Created by Hrvoje Hrvoić on 2025-09-03.
//

import SwiftUI

/// Login Wireframe
/// Assembles the Login module. Navigation actions go through `Navigator`.
struct LoginWireframe: View {

    @State private var presenter: LoginPresenter

    init(navigation: AppNavigation) {
        _presenter = State(initialValue: LoginPresenter(
            interactor: LoginInteractor(),
            wireframe: Navigator(navigation: navigation)
        ))
    }

    var body: some View {
        LoginView(presenter: presenter)
    }
}

// MARK: - LoginWireframeInterface Implementation

extension LoginWireframe {

    @MainActor
    struct Navigator: LoginWireframeInterface {

        let navigation: AppNavigation

        func navigateToHome() {
            navigation.setRoot(.home)
        }
    }
}
