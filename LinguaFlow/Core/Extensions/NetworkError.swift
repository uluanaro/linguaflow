//
//  NetworkError.swift
//  LinguaFlow
//
//  Created by uluana_roshina on 19.06.2026.
//
import Foundation

enum NetworkError: LocalizedError {
    case invalidURL
    case invalidResponse
    case decodingFailed
    case unpredictableStatusCode(code: Int)
    case noInternet
    
    var errorDescription: String? {
        switch self {
        case .noInternet:
            return "Нет подключения к интернету"
        case .invalidURL:
            return "Неправильный URL"
        case .invalidResponse:
            return "Неправильный ответ"
        case .decodingFailed:
            return "Ошибка декодирования"
        case .unpredictableStatusCode(code: let code):
            return "Неизвестный статус \(code)"
        }
    }
}
