//
//  ShowService.swift
//  Viper-Demo
//
//  Created by Zvonimir Medak on 06.10.2021..
//  Copyright © 2021 Infinum. All rights reserved.
//

import Foundation
import Alamofire
import Japx

final class ShowService: Sendable {

    static let shared = ShowService()

    private init() {}

    func getShows() async throws -> [Show] {
        try await get(AllShowsResponse.self, from: Constants.API.shows).shows
    }

    func getAllReviews(for showId: String) async throws -> [Review] {
        let url = Constants.API.showDetails
            .appendingPathComponent(showId)
            .appendingPathComponent("/reviews")
        return try await get(ReviewResponse.self, from: url).reviews
    }

    func getShowDetails(for showId: String) async throws -> Show {
        let url = Constants.API.showDetails.appendingPathComponent(showId)
        return try await get(ShowDetailsResponse.self, from: url).show
    }
}

private extension ShowService {

    func get<Response: Decodable>(_ type: Response.Type, from url: URL) async throws -> Response {
        let data = try await AF.request(url, interceptor: AuthInterceptor())
            .validate()
            .serializingData()
            .value
        let decoder = JapxDecoder()
        decoder.jsonDecoder.keyDecodingStrategy = .convertFromSnakeCase
        return try decoder.decode(type, from: data)
    }
}
