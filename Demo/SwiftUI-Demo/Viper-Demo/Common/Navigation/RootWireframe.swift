//
//  RootWireframe.swift
//  Viper-Demo
//
//  Created by Hrvoje Hrvoić on 2026-12-02.
//  Copyright (c) 2026 Infinum. All rights reserved.
//

import SwiftUI

/// Owns the app navigation state and its navigation stack, and swaps the root module
/// when the user logs in or out.
struct RootWireframe: View {

    @State private var navigation: AppNavigation

    init(initialRoot: AppNavigation.Root) {
        _navigation = State(initialValue: AppNavigation(root: initialRoot))
    }

    var body: some View {
        NavigationStack(path: $navigation.path) {
            switch navigation.root {
            case .login:
                LoginWireframe(navigation: navigation)
            case .home:
                HomeWireframe(navigation: navigation)
            }
        }
    }
}
