//
//  WeatherData.swift
//  WeatherApp
//
//  Created by Jann Aleli Zaplan on 2026-01-17.
//

import Foundation

struct WeatherResponse: Codable {
    let consolidatedWeather: [ConsolidatedWeather]
    let time: String
    let sunRise: String
    let sunSet: String
    let timezoneName: String
    let parent: Parent
    let sources: [Source]
    let title: String
    let locationType: String
    let woeid: Int
    let lattLong: String
    let timezone: String

    enum CodingKeys: String, CodingKey {
        case consolidatedWeather = "consolidated_weather"
        case time
        case sunRise = "sun_rise"
        case sunSet = "sun_set"
        case timezoneName = "timezone_name"
        case parent
        case sources
        case title
        case locationType = "location_type"
        case woeid
        case lattLong = "latt_long"
        case timezone
    }
}


struct Source: Codable {
    let title: String
    let slug: String
    let url: String
    let crawlRate: Int

    enum CodingKeys: String, CodingKey {
        case title
        case slug
        case url
        case crawlRate = "crawl_rate"
    }
}
