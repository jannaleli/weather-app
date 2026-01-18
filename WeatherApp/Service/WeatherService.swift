//
//  WeatherService.swift
//  WeatherApp
//
//  Created by Jann Aleli Zaplan on 2026-01-17.
//

import Foundation

enum WeatherError: Error, Equatable {
    case invalidURL
    case networkError(String)
    case decodingError(String)
    case invalidResponse

    static func == (lhs: WeatherError, rhs: WeatherError) -> Bool {
        switch (lhs, rhs) {
        case (.invalidURL, .invalidURL),
             (.invalidResponse, .invalidResponse):
            return true
        case (.networkError(let lhsMsg), .networkError(let rhsMsg)):
            return lhsMsg == rhsMsg
        case (.decodingError(let lhsMsg), .decodingError(let rhsMsg)):
            return lhsMsg == rhsMsg
        default:
            return false
        }
    }
}

protocol URLSessionProtocol {
    func data(from url: URL) async throws -> (Data, URLResponse)
}

extension URLSession: URLSessionProtocol {}

class WeatherService {
    private let baseURL = "https://cdn.faire.com/static/mobile-take-home"
    private let session: URLSessionProtocol

    init(session: URLSessionProtocol = URLSession.shared) {
        self.session = session
    }

    func fetchWeather(for woeid: Int) async throws -> WeatherResponse {
        guard let url = URL(string: "\(baseURL)/\(woeid).json") else {
            throw WeatherError.invalidURL
        }

        do {
            let (data, response) = try await session.data(from: url)

            guard let httpResponse = response as? HTTPURLResponse,
                  (200...299).contains(httpResponse.statusCode) else {
                throw WeatherError.invalidResponse
            }

            let decoder = JSONDecoder()
            let weatherResponse = try decoder.decode(WeatherResponse.self, from: data)
            return weatherResponse
        } catch let error as DecodingError {
            throw WeatherError.decodingError(error.localizedDescription)
        } catch let error as WeatherError {
            throw error
        } catch {
            throw WeatherError.networkError(error.localizedDescription)
        }
    }
}
