//
//  ReviewWordViewModel.swift
//  LinguaFlow
//
//  Created by uluana_roshina on 06.07.2026.
//

import Combine
import Foundation

@MainActor
final class ReviewWordViewModel: ObservableObject {
    @Published var currentWord: Word?
    @Published var isAnswerRevealed: Bool = false
    @Published var isLoading: Bool = false
    @Published var aiExplanation: String?
    @Published var errorMessage: String?
    
    private var dueWords: [Word] = []
    private var wordRepository: WordRepositoryProtocol
    private var reviewUseCase: ReviewWordUseCase
    private var aiService: AIServiceProtocol
    private var notificationService: NotificationServiceProtocol
    
    private var currentLanguage: Language?
    
    init(repository: WordRepositoryProtocol, aiService: AIServiceProtocol, notificationService: NotificationServiceProtocol) {
        self.wordRepository = repository
        self.aiService = aiService
        self.notificationService = notificationService
        self.reviewUseCase = ReviewWordUseCase(repository: repository, notificationService: notificationService)
    }
    
    func loadDueWords(for language: Language) {
        currentLanguage = language
        dueWords = wordRepository.fetchDueWords(for: language.id)
        currentWord = dueWords.first
        isAnswerRevealed = false

        Task {
            try? await notificationService.requestPermission()
        }

    }
    
    func revealAnswer() {
        isAnswerRevealed = true
    }
    
    func submitReview(quality: Int) {
        guard let word = currentWord else { return }
        
        do {
            try reviewUseCase.execute(word: word, quality: quality)
            dueWords.removeFirst()
            currentWord = dueWords.first
            isAnswerRevealed = false
            aiExplanation = nil
        } catch {
            errorMessage = error.localizedDescription
            return
        }
    }
    
    func explainWord() async {
        guard let word = currentWord, let language = currentLanguage else { return }
        isLoading = true
        do {
            aiExplanation = try await aiService.explain(word: word.original, in: language.name)
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
    
