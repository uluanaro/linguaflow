//
//  LinguaFlowTests.swift
//  LinguaFlowTests
//
//  Created by uluana_roshina on 28.06.2026.
//

import Testing
import Foundation
@testable import LinguaFlow

struct SM2AlgorithmTests {
    @Test func correctAnswer_increasesInterval() throws {
        var word = Word(
            languageId: UUID(),
            original: "Hund",
            translation: "Собака",
        )
        let result = SM2Algorithm.calculate(word:word, quality: 2)
        
        #expect(result.interval == 1)
        #expect(result.repetitions == 1)
    }
    
    @Test func wrongAnswer_resetsProgress() throws {
        var word = Word(
            languageId: UUID(),
            original: "Hund",
            translation: "Собака"
        )
        word.repetitions = 5
        word.interval = 30
        let result = SM2Algorithm.calculate(word:word, quality: 0)
        
        #expect(result.interval == 1)
        #expect(result.repetitions == 0)
    }
    
    @Test func enoughEaseFactor_neverBelowMinimum() throws {
        var word = Word(
            languageId: UUID(),
            original: "Hund",
            translation: "Собака"
        )
        word.easeFactor = 1
        let result = SM2Algorithm.calculate(word:word, quality: 0)
        let result2 = SM2Algorithm.calculate(word: result, quality: 0)
        
        #expect(result2.easeFactor >= 1.3)
      
    }
}

struct ReviewWordUseCaseTests {
    
    @Test func execute_schedulesNotificationForUpdatedWord() throws {
        let repositorySpy = WordRepositorySpy()
        let notificationSpy = NotificationServiceSpy()
        let useCase = ReviewWordUseCase(
            repository: repositorySpy,
            notificationService: notificationSpy
        )
        let word = Word(languageId: UUID(), original: "Haus", translation: "дом")
        try useCase.execute(word: word, quality: 5)
        
        #expect(notificationSpy.scheduleReviewCalled)
        #expect(notificationSpy.scheduledWord != nil)
    }
        
    @Test func execute_schedulesUpdatedWord_notOriginal() throws {
        let repositorySpy = WordRepositorySpy()
        let notificationSpy = NotificationServiceSpy()
        let useCase = ReviewWordUseCase(
            repository: repositorySpy,
            notificationService: notificationSpy
        )
        let word = Word(languageId: UUID(), original: "Katze", translation: "кошка")

        try useCase.execute(word: word, quality: 5)
        let scheduled = try #require(notificationSpy.scheduledWord)
        #expect(scheduled.repetitions > 0)
    }
}

struct WordListViewModelTests {
    
    @Test @MainActor
    func deleteWord_cancelsNotificationForThatWord() throws {
        let repositorySpy = WordRepositorySpy()
        let notificationSpy = NotificationServiceSpy()
        let viewModel = WordListViewModel(
            repository: repositorySpy,
            notificationService: notificationSpy
        )
        let word = Word(languageId: UUID(), original: "Vogel", translation: "птица")
        viewModel.deleteWord(word)
        #expect(notificationSpy.cancelReviewCalled)
        #expect(notificationSpy.cancelledWord?.id == word.id)
    }
    
    enum TestError: Error {
        case deleteFailed
    }
    
    @Test @MainActor
    func deleteWord_notCancelReview() throws {
        let repositorySpy = WordRepositorySpy()
        let notificationSpy = NotificationServiceSpy()
            let viewModel = WordListViewModel(repository: repositorySpy, notificationService: notificationSpy)
        
        let word = Word(languageId: UUID(), original: "Vogel", translation: "птица")
        repositorySpy.errorToThrow = TestError.deleteFailed
        viewModel.deleteWord(word)
        #expect(!notificationSpy.cancelReviewCalled)
        
    }
}
