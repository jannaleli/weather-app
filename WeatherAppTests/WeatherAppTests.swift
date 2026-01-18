//
//  WeatherAppTests.swift
//  WeatherAppTests
//
//  Created by Jann Aleli Zaplan on 2026-01-17.
//

import Testing
import Foundation
@testable import WeatherApp

// MARK: - Mock URLSession

class MockURLSession: URLSessionProtocol {
    var mockData: Data?
    var mockResponse: URLResponse?
    var mockError: Error?

    func data(from url: URL) async throws -> (Data, URLResponse) {
        if let error = mockError {
            throw error
        }

        let data = mockData ?? Data()
        let response = mockResponse ?? HTTPURLResponse(
            url: url,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )!

        return (data, response)
    }
}

// MARK: - Test Data

let validWeatherJSON = """
{
    "consolidated_weather": [
        {
            "id": 123456,
            "weather_state_name": "Light Cloud",
            "weather_state_abbr": "lc",
            "wind_direction_compass": "NW",
            "created": "2026-01-17T12:00:00.000000Z",
            "applicable_date": "2026-01-17",
            "min_temp": 11.0,
            "max_temp": 17.0,
            "the_temp": 16.0,
            "wind_speed": 10.5,
            "wind_direction": 315.0,
            "air_pressure": 1013.0,
            "humidity": 65,
            "visibility": 10.0,
            "predictability": 70
        }
    ],
    "time": "2026-01-17T12:00:00.000000-05:00",
    "sun_rise": "2026-01-17T07:30:00.000000-05:00",
    "sun_set": "2026-01-17T17:00:00.000000-05:00",
    "timezone_name": "LMT",
    "parent": {
        "title": "Canada",
        "location_type": "Country",
        "woeid": 23424775,
        "latt_long": "56.954681,-98.308968"
    },
    "sources": [
        {
            "title": "Weather Underground",
            "slug": "wunderground",
            "url": "https://www.wunderground.com/",
            "crawl_rate": 720
        }
    ],
    "title": "Toronto",
    "location_type": "City",
    "woeid": 4418,
    "latt_long": "43.648560,-79.385368",
    "timezone": "America/Toronto"
}
"""

// MARK: - WeatherService Tests

struct WeatherServiceTests {

    @Test func fetchWeatherSuccess() async throws {
        let mockSession = MockURLSession()
        mockSession.mockData = validWeatherJSON.data(using: .utf8)
        mockSession.mockResponse = HTTPURLResponse(
            url: URL(string: "https://cdn.faire.com/static/mobile-take-home/4418.json")!,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )

        let service = WeatherService(session: mockSession)
        let response = try await service.fetchWeather(for: 4418)

        #expect(response.title == "Toronto")
        #expect(response.woeid == 4418)
        #expect(response.consolidatedWeather.count == 1)

        let weather = response.consolidatedWeather[0]
        #expect(weather.weatherStateName == "Light Cloud")
        #expect(weather.theTemp == 16.0)
        #expect(weather.minTemp == 11.0)
        #expect(weather.maxTemp == 17.0)
    }

    @Test func fetchWeatherInvalidResponse() async throws {
        let mockSession = MockURLSession()
        mockSession.mockData = validWeatherJSON.data(using: .utf8)
        mockSession.mockResponse = HTTPURLResponse(
            url: URL(string: "https://cdn.faire.com/static/mobile-take-home/4418.json")!,
            statusCode: 404,
            httpVersion: nil,
            headerFields: nil
        )

        let service = WeatherService(session: mockSession)

        do {
            _ = try await service.fetchWeather(for: 4418)
            #expect(Bool(false), "Expected error to be thrown")
        } catch let error as WeatherError {
            #expect(error == .invalidResponse)
        }
    }

    @Test func fetchWeatherDecodingError() async throws {
        let mockSession = MockURLSession()
        mockSession.mockData = "{ invalid json }".data(using: .utf8)
        mockSession.mockResponse = HTTPURLResponse(
            url: URL(string: "https://cdn.faire.com/static/mobile-take-home/4418.json")!,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )

        let service = WeatherService(session: mockSession)

        do {
            _ = try await service.fetchWeather(for: 4418)
            #expect(Bool(false), "Expected error to be thrown")
        } catch let error as WeatherError {
            if case .decodingError = error {
                #expect(Bool(true))
            } else {
                #expect(Bool(false), "Expected decodingError but got \(error)")
            }
        }
    }

    @Test func fetchWeatherNetworkError() async throws {
        let mockSession = MockURLSession()
        mockSession.mockError = NSError(domain: "TestError", code: -1, userInfo: nil)

        let service = WeatherService(session: mockSession)

        do {
            _ = try await service.fetchWeather(for: 4418)
            #expect(Bool(false), "Expected error to be thrown")
        } catch let error as WeatherError {
            if case .networkError = error {
                #expect(Bool(true))
            } else {
                #expect(Bool(false), "Expected networkError but got \(error)")
            }
        }
    }
}

// MARK: - WeatherData Model Tests

struct WeatherDataTests {

    @Test func decodeWeatherResponse() throws {
        let data = validWeatherJSON.data(using: .utf8)!
        let decoder = JSONDecoder()
        let response = try decoder.decode(WeatherResponse.self, from: data)

        #expect(response.title == "Toronto")
        #expect(response.woeid == 4418)
        #expect(response.timezone == "America/Toronto")
        #expect(response.parent.title == "Canada")
        #expect(response.sources.count == 1)
    }

    @Test func consolidatedWeatherProperties() throws {
        let data = validWeatherJSON.data(using: .utf8)!
        let decoder = JSONDecoder()
        let response = try decoder.decode(WeatherResponse.self, from: data)

        let weather = response.consolidatedWeather[0]
        #expect(weather.id == 123456)
        #expect(weather.weatherStateAbbr == "lc")
        #expect(weather.windDirectionCompass == "NW")
        #expect(weather.humidity == 65)
        #expect(weather.predictability == 70)
    }
}
