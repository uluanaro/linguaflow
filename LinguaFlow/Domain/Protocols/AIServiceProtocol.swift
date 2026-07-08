//
//  AIServiceProtocol.swift
//  LinguaFlow
//
//  Created by uluana_roshina on 17.06.2026.
//
import Foundation

protocol AIServiceProtocol {
    func explain(word: String, in language: String) async throws -> String
    func generateExamples(for word: String, in language: String) async throws -> [String]
    func suggestResources(for language: String) async throws -> [String]
}
