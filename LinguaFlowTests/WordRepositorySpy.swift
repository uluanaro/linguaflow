//
//  WordRepositorySpy.swift
//  LinguaFlow
//
//  Created by uluana_roshina on 08.07.2026.
//
import Foundation
@testable import LinguaFlow

final class WordRepositorySpy: WordRepositoryProtocol {
    
    var fetchWordsResult: [Word] = []
    var fetchWordsCalled: Bool = false
    func fetchWords(for languageId: UUID) throws -> [Word] {
        fetchWordsCalled = true
        return fetchWordsResult
    }
    var wasSaveCalled: Bool = false
    func save(_ word: Word) throws {
        wasSaveCalled = true
    }
    var wasUpdateCalled: Bool = false
    func update(_ word: Word) throws {
        wasUpdateCalled = true
    }
    var errorToThrow: Error?
    var wasDeleteCalled: Bool = false
    func delete(_ word: Word) throws {
        wasDeleteCalled = true
        if let errorToThrow {
            throw errorToThrow
        }
    }
    
    enum TestError: Error {
        case deleteFailed
    }
    
    var fetchDueWordsResult: [Word] = []
    var fetchDueWordsCalled: Bool = false
    func fetchDueWords(for languageId: UUID) -> [Word] {
        fetchDueWordsCalled = true
        return fetchDueWordsResult
    }
}
