//
//  Viper_DemoApp.swift
//  Viper-Demo
//
//  Created by Hrvoje Hrvoić on 2025-09-03.
//

import SwiftUI

@main
struct Viper_DemoApp: App {

    var body: some Scene {
        WindowGroup {
            RootWireframe(initialRoot: UserService.shared.isUserRemembered ? .home : .login)
        }
    }
}
