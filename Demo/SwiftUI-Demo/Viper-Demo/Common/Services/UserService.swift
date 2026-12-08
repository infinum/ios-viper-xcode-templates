//
//  UserService.swift
//  Viper-Demo
//
//  Created by Zvonimir Medak on 05.10.2021..
//  Copyright © 2021 Infinum. All rights reserved.
//

import Foundation
import Alamofire
import Japx

final class UserService: Sendable {

    static let shared = UserService()

    private var userDefaults: UserDefaults { .standard }

    private init() {}

    var isUserRemembered: Bool {
        userDefaults.bool(forKey: Constants.UserDefaults.remember)
    }

    func login(with email: String, _ password: String) async throws -> User {
        try await authenticate(at: Constants.API.login, email: email, password: password)
    }

    func register(with email: String, _ password: String) async throws -> User {
        try await authenticate(at: Constants.API.register, email: email, password: password)
    }

    func rememberUser() {
        userDefaults.set(true, forKey: Constants.UserDefaults.remember)
    }

    func removeUser() {
        userDefaults.removeObject(forKey: Constants.UserDefaults.remember)
        userDefaults.removeObject(forKey: Constants.UserDefaults.expiry)
        userDefaults.removeObject(forKey: Constants.UserDefaults.client)
        userDefaults.removeObject(forKey: Constants.UserDefaults.token)
        userDefaults.removeObject(forKey: Constants.UserDefaults.uid)
    }
}

private extension UserService {

    func authenticate(at url: URL, email: String, password: String) async throws -> User {
        let response = await AF.request(
            url,
            method: .post,
            parameters: ["email": email, "password": password],
            encoding: URLEncoding.default
        )
            .validate()
            .serializingData()
            .response
        saveHeaders(from: response.response)
        let data = try response.result.get()
        return try JapxDecoder().decode(AuthResponse.self, from: data).user
    }

    // This is just an example and tokens should not be stored via UserDefaults in production
    // For the simplicity we used UserDefaults
    func saveHeaders(from response: HTTPURLResponse?) {
        if let token = response?.headers.dictionary["access-token"],
           let expiry = response?.headers.dictionary["expiry"],
           let client = response?.headers.dictionary["client"],
           let uid = response?.headers.dictionary["uid"] {
            userDefaults.set(token, forKey: Constants.UserDefaults.token)
            userDefaults.set(expiry, forKey: Constants.UserDefaults.expiry)
            userDefaults.set(client, forKey: Constants.UserDefaults.client)
            userDefaults.set(uid, forKey: Constants.UserDefaults.uid)
        }
    }
}
