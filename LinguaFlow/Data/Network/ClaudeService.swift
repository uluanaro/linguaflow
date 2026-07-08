//
//  ClaudeService.swift
//  LinguaFlow
//
//  Created by uluana_roshina on 20.06.2026.
//
import Foundation
struct ClaudeMessage: Codable {
    let role: String
    let content: String
}
struct ClaudeRequest: Codable {
    let model: String
    let maxTokens: Int
    let system: String
    let messages: [ClaudeMessage]
    
    enum CodingKeys: String, CodingKey {
        case model
        case maxTokens = "max_tokens"
        case system
        case messages
    }
}
struct ClaudeResponse: Codable {
    let content: [ContentBlock]
}
struct ContentBlock: Codable {
    let type: String
    let text: String
}
final class ClaudeService: AIServiceProtocol {
    static let shared: ClaudeService = .init()
    private init() {}
    
    private let apiKey = Secrets.anthropicAPIKey
    private let baseURL = "https://api.anthropic.com/v1/messages"
    private var headers: [String: String] {
        [
            "x-api-key": apiKey,
            "anthropic-version": "2023-06-01"
        ]
    }
    private func sendMessage(system: String, userMessage: String) async throws -> String {
        guard let url = URL(string: baseURL) else {
            throw NetworkError.invalidURL
        }
        
        let request = ClaudeRequest(
            model: "claude-haiku-4-5-20251001",
            maxTokens: 500,
            system: system,
            messages: [ClaudeMessage(role: "user", content: userMessage)]
        )
        
        let response: ClaudeResponse = try await APIClient.shared.post(
            url: url,
            body: request,
            headers: headers
        )
        
        guard let firstBlock = response.content.first else {
            throw NetworkError.invalidResponse
        }
        
        return firstBlock.text
    }
    
    func explain(word: String, in language: String) async throws -> String {
        try await sendMessage(
            system: """
            Ты помощник по изучению языков.
            Отвечай кратко и понятно на русском языке.
            Давай примеры использования слова в предложениях.
        """,
            userMessage: "Объясни слово '\(word)' на языке \(language)")
    }
    func generateExamples(for word: String, in language: String) async throws -> [String] {
        let text = try await sendMessage(
            system: """
            Тебе надо помочь пользователю понять, в каком контексте лучше использовать слово.
            Составляй разные предложения, которые показывают варианты использования слова.
            Старайся, чтобы примеры были запоминающимися или даже абсурдными.
            Верни примеры предложений, каждое на новой строке.
        """,
            userMessage: "Составь 5 примеров предложений со словом '\(word)' на языке \(language)"
        )
        return text.split(separator: "\n")
                .map { String($0) }
                .filter { !$0.isEmpty }
    }
    
    func suggestResources(for language: String) async throws -> [String] {
        let text = try await sendMessage(
            system: """
            Тебе надо помочь пользователю подобрать качественные материалы, подходящие его уровню владения языком. Также не забудь указать где именно пользователь может найти интересующую его информацию(если это какой-то учебник, то укажи страницы, на которых рассказывается тема)
        """,
            userMessage: "Посоветуй материалы и ресуры по языку: \(language)"
        )
        return text.split(separator: "\n")
                .map { String($0) }
                .filter { !$0.isEmpty }
    }
    }
