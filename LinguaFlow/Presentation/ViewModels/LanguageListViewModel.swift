//
//  LanguageListViewModel.swift
//  LinguaFlow
//
//  Created by uluana_roshina on 18.06.2026.
//
import Foundation
import Combine

@MainActor
final class LanguageListViewModel: ObservableObject {
    @Published var languages: [Language] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    private let repository: LanguageRepositoryProtocol
    
    init(repository: LanguageRepositoryProtocol) {
        self.repository = repository
    }
    
    func loadLanguages() {
        isLoading = true
        errorMessage = nil
        
        do {
            languages = try repository.fetchAll()
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func addLanguage(_ language: Language) {
        do {
            try repository.save(language)
            loadLanguages()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func deleteLanguage(_ language: Language) {
        do {
            try repository.delete(language)
            loadLanguages()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
