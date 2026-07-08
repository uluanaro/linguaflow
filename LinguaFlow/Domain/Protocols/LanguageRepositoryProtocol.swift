//
//  LanguageRepositoryProtocol.swift
//  LinguaFlow
//
//  Created by uluana_roshina on 17.06.2026.
//
import Foundation

protocol LanguageRepositoryProtocol {
    func fetchAll() throws -> [Language]
    func save(_ language: Language) throws
    func delete(_ language: Language) throws
}
