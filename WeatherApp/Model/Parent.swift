//
//  Parent.swift
//  WeatherApp
//
//  Created by Jann Aleli Zaplan on 2026-01-18.
//

struct Parent: Codable {
    let title: String
    let locationType: String
    let woeid: Int
    let lattLong: String

    enum CodingKeys: String, CodingKey {
        case title
        case locationType = "location_type"
        case woeid
        case lattLong = "latt_long"
    }
}
