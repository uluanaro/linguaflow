//
//  ReviewWordUseCase.swift
//  LinguaFlow
//
//  Created by uluana_roshina on 28.06.2026.
//
import Foundation

final class ReviewWordUseCase {
    private let wordRepository: WordRepositoryProtocol
    private let notificationService: NotificationServiceProtocol
    
    init(repository: WordRepositoryProtocol, notificationService: NotificationServiceProtocol) {
        self.wordRepository = repository
        self.notificationService = notificationService
    }
    
    func execute(word: Word, quality: Int) throws {
        let updatedWord = SM2Algorithm.calculate(word: word, quality: quality)
        try wordRepository.save(updatedWord)
        notificationService.scheduleReview(for: updatedWord)
    }
}
