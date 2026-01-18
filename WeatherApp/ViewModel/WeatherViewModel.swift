//
//  WeatherViewModel.swift
//  WeatherApp
//
//  Created by Jann Aleli Zaplan on 2026-01-17.
//

import Foundation
import Combine

enum LoadingState {
    case idle
    case loading
    case success(WeatherResponse)
    case error(String)
}

@MainActor
class WeatherViewModel: ObservableObject {
    
    @Published var state: LoadingState = .idle

    private let weatherService: WeatherService
    private let locationId: Int

    init(weatherService: WeatherService = WeatherService(), locationId: Int = 4418) {
        self.weatherService = weatherService
        self.locationId = locationId
    }

    func fetchWeather() async {
        state = .loading

        do {
            let response = try await weatherService.fetchWeather(for: locationId)
            state = .success(response)
        } catch let error as WeatherError {
            switch error {
            case .invalidURL:
                state = .error("Invalid URL")
            case .networkError(let underlyingError):
                state = .error("Network error: \(underlyingError.description)")
            case .decodingError(let underlyingError):
                state = .error("Failed to parse weather data: \(underlyingError.description)")
            case .invalidResponse:
                state = .error("Invalid response from server")
            }
        } catch {
            state = .error("An unexpected error occurred")
        }
    }

    var cityName: String {
        if case .success(let response) = state {
            return response.title
        }
        return ""
    }

    var currentWeather: ConsolidatedWeather? {
        if case .success(let response) = state {
            return response.consolidatedWeather.first
        }
        return nil
    }

    var temperatureString: String {
        guard let weather = currentWeather else { return "--" }
        return "\(Int(round(weather.theTemp)))°"
    }

    var weatherCondition: String {
        currentWeather?.weatherStateName ?? ""
    }

    var lowHighString: String {
        guard let weather = currentWeather else { return "" }
        return "L: \(Int(round(weather.minTemp)))° H: \(Int(round(weather.maxTemp)))°"
    }

    var weatherIconURL: URL? {
        guard let abbr = currentWeather?.weatherStateAbbr else { return nil }
        return URL(string: "https://cdn.faire.com/static/mobile-take-home/icons/\(abbr).png")
    }
}
