//
//  DependencyFactory.swift
//  LinguaFlow
//
//  Created by uluana_roshina on 05.07.2026.
//
import Foundation
import CoreData

final class DependencyFactory {
    static let shared = DependencyFactory()
    private init() {}
    
    private let context = PersistenceController.shared.container.viewContext
    
    lazy var languageRepository: LanguageRepositoryProtocol = LanguageRepository(context: context)
    lazy var wordRepository: WordRepositoryProtocol = WordRepository(context: context)
    lazy var aiService: AIServiceProtocol = ClaudeService.shared
    lazy var notificationService: NotificationServiceProtocol = NotificationService.shared
    
    func makeLanguageListViewModel() -> LanguageListViewModel {
        LanguageListViewModel(repository: languageRepository)
    }
    
    func makeWordListViewModel() -> WordListViewModel {
        WordListViewModel(repository: wordRepository, notificationService: notificationService)
    }
    
    func makeReviewWordViewModel() -> ReviewWordViewModel {
        ReviewWordViewModel(repository: wordRepository, aiService: aiService, notificationService: notificationService)
    }
}
    
