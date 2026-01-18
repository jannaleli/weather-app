//
//  WeatherView.swift
//  WeatherApp
//
//  Created by Jann Aleli Zaplan on 2026-01-17.
//

import SwiftUI

struct WeatherView: View {
    @StateObject private var viewModel = WeatherViewModel()

    var body: some View {
        VStack {
            switch viewModel.state {
            case .idle:
                Color.clear
                    .onAppear {
                        Task {
                            await viewModel.fetchWeather()
                        }
                    }

            case .loading:
                ProgressView("Loading weather...")
                    .progressViewStyle(CircularProgressViewStyle())

            case .success:
                weatherContent

            case .error(let message):
                errorView(message: message)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
    }

    private var weatherContent: some View {
        VStack(spacing: 8) {
            Text(viewModel.cityName)
                .font(.largeTitle)
                .fontWeight(.medium)

            HStack(spacing: 4) {
                AsyncImage(url: viewModel.weatherIconURL) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                } placeholder: {
                    ProgressView()
                }
                .frame(width: 50, height: 50)

                Text(viewModel.temperatureString)
                    .font(.system(size: 64, weight: .thin))
            }

            Text(viewModel.weatherCondition)
                .font(.subheadline)
                .foregroundColor(.secondary)

            Text(viewModel.lowHighString)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding()
    }

    private func errorView(message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundColor(.red)

            Text("Error")
                .font(.headline)

            Text(message)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            Button("Retry") {
                Task {
                    await viewModel.fetchWeather()
                }
            }
            .buttonStyle(.borderedProminent)
        }
    }
}

#Preview {
    WeatherView()
}
