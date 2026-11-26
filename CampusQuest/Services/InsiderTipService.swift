//
//  InsiderTipService.swift
//  Uniflow (CampusQuest)
//

import Foundation

enum InsiderTipError: LocalizedError {
    case invalidURL
    case networkFailure(Error)
    case invalidResponse
    case decodingFailure
    case tipNotFound

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The insider tip service URL is invalid."
        case .networkFailure:
            return "Unable to load Senior Insider Tip. Check your connection and try again."
        case .invalidResponse:
            return "The tip server returned an unexpected response."
        case .decodingFailure:
            return "Could not read the insider tip data."
        case .tipNotFound:
            return "No insider tip is available for this module yet."
        }
    }
}

final class InsiderTipService {

    static let shared = InsiderTipService()

    // GitHub Gist raw JSON endpoint hosting an array of InsiderTip objects
    private let endpointURLString = "https://gist.githubusercontent.com/Mukul-Rajain/653e15265bfc3aa31b147df6db7940c8/raw"

    private init() {}

    func fetchTip(for moduleID: String, completion: @escaping (Result<InsiderTip, InsiderTipError>) -> Void) {
        guard let url = URL(string: endpointURLString) else {
            DispatchQueue.main.async {
                completion(.failure(.invalidURL))
            }
            return
        }

        let request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 10)

        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("[InsiderTipService] Network error: \(error.localizedDescription)")
                    completion(.failure(.networkFailure(error)))
                    return
                }

                guard let httpResponse = response as? HTTPURLResponse,
                      (200...299).contains(httpResponse.statusCode),
                      let data = data else {
                    print("[InsiderTipService] Invalid HTTP response")
                    completion(.failure(.invalidResponse))
                    return
                }

                do {
                    let tips = try JSONDecoder().decode([InsiderTip].self, from: data)
                    if let match = tips.first(where: { $0.moduleId == moduleID }) {
                        completion(.success(match))
                    } else {
                        completion(.failure(.tipNotFound))
                    }
                } catch {
                    print("[InsiderTipService] Decoding error: \(error)")
                    completion(.failure(.decodingFailure))
                }
            }
        }.resume()
    }
}
