//
//  WordRepositoryProtocol.swift
//  LinguaFlow
//
//  Created by uluana_roshina on 17.06.2026.
//
import Foundation

protocol WordRepositoryProtocol {
    func fetchWords(for languageId: UUID) throws -> [Word]
    func save(_ word: Word) throws
    func update(_ word: Word) throws
    func delete(_ word: Word) throws
    func fetchDueWords(for languageId: UUID) -> [Word]
}
