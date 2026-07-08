//
//  WordListViewModel.swift
//  LinguaFlow
//
//  Created by uluana_roshina on 21.06.2026.
//
import Combine
import Foundation

@MainActor
final class WordListViewModel: ObservableObject {
    @Published var searchText: String = ""
    @Published var filteredWords: [Word] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    private let repository: WordRepositoryProtocol
    private let notificationService: NotificationServiceProtocol
    
    private var allWords: [Word] = []
    private var cancellables = Set<AnyCancellable>()
    
    init(repository: WordRepositoryProtocol, notificationService: NotificationServiceProtocol) {
        self.repository = repository
        self.notificationService = notificationService
        setupSearch()
    }
    
    private func setupSearch() {
        $searchText
            .debounce(for: 0.3, scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] text in
                guard let self else { return }
                if text.isEmpty {
                    filteredWords = allWords
                } else {
                    filteredWords = allWords.filter {
                        $0.original.localizedCaseInsensitiveContains(text)
                    }
                }
            }
            .store(in: &cancellables)
    }
    func loadWords (for languageId: UUID) {
        isLoading = true
        errorMessage = nil
        
        do {
            allWords = try repository.fetchWords(for: languageId)
            filteredWords = allWords
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    func addWord (_ word: Word) {
        do {
            try repository.save(word)
            loadWords(for: word.languageId)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    func deleteWord (_ word: Word) {
        do {
            try repository.delete(word)
            self.notificationService.cancelReview(for: word)
            loadWords(for: word.languageId)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
