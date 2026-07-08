//
//  APIClient.swift
//  LinguaFlow
//
//  Created by uluana_roshina on 19.06.2026.
//
import Foundation

final class APIClient {
    static let shared = APIClient()
    private init() {}
    
    private let session = URLSession.shared
    
    func get<T: Decodable>(url: URL) async throws -> T {
        let (data, response) = try await session.data(from: url)
        try validateResponse(response)
        return try decode(data)
    }
    
    func post<T: Decodable, B: Encodable>(url: URL, body: B, headers: [String: String] = [:]) async throws -> T {
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        for (key, value) in headers {
               request.setValue(value, forHTTPHeaderField: key)
           }
        request.httpBody = try JSONEncoder().encode(body)
        
        let (data, response) = try await session.data(for: request)
        try validateResponse(response)
        return try decode(data)
    }
    
    private func validateResponse(_ response: URLResponse) throws {
        guard let http = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }
        switch http.statusCode {
        case 200...299: break
        case 401: throw NetworkError.invalidResponse
        default: throw NetworkError.unpredictableStatusCode(code: http.statusCode)
        }
    }
    
    private func decode<T: Decodable>(_ data: Data) throws -> T {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw NetworkError.decodingFailed
        }
    }
}
