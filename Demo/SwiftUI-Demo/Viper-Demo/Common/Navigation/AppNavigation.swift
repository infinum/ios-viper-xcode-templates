//
//  AppNavigation.swift
//  Viper-Demo
//
//  Created by Hrvoje Hrvoić on 2026-12-02.
//  Copyright (c) 2026 Infinum. All rights reserved.
//

import SwiftUI

/// Owns the navigation state. Wireframes register destinations in their body,
/// and their navigators change the state through this object.
@Observable
@MainActor
final class AppNavigation {

    enum Root {
        case login
        case home
    }

    private(set) var root: Root
    var path = NavigationPath()

    init(root: Root) {
        self.root = root
    }

    func push(_ destination: some Hashable) {
        path.append(destination)
    }

    func setRoot(_ root: Root) {
        path = NavigationPath()
        self.root = root
    }
}
