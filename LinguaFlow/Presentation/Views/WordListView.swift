//
//  WordListView.swift
//  LinguaFlow
//
//  Created by uluana_roshina on 06.07.2026.
//
import SwiftUI

struct WordListView: View {
    let language: Language
    @State private var showReview = false
    @StateObject private var viewModel = DependencyFactory.shared.makeWordListViewModel()
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    private func accessibilityText(for word: Word) -> String {
        var text = "\(word.original). Перевод: \(word.translation)"
        if let transcription = word.transcription, !transcription.isEmpty {
            text += ". Транскрипция: \(transcription)"
        }
        return text
    }
    
    private func wordContent(for word: Word) -> some View {
        Group {
            Text(word.original)
                .font(.largeTitle)
            VStack(alignment: .leading) {
                Text(word.translation)
                    .font(.headline)
                Text(word.transcription ?? "")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
    
    var body: some View {
        Group {
            if viewModel.isLoading {
                ProgressView("Загрузка...")
            } else if viewModel.filteredWords.isEmpty {
                if viewModel.searchText.isEmpty {
                    ContentUnavailableView(
                        "Нет слов",
                        systemImage: "text.book.closed",
                        description: Text("Добавьте первое слово для изучения")
                    )
                } else {
                    ContentUnavailableView.search(text: viewModel.searchText)
                }
            } else {
                List{
                    ForEach(viewModel.filteredWords) { word in
                        Group {
                            if dynamicTypeSize >= .accessibility1 {
                                VStack(alignment: .leading) {
                                    wordContent(for: word)
                                }
                            } else {
                                HStack {
                                    wordContent(for: word)
                                }
                            }
                        }
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(accessibilityText(for: word))
                    }
                    .onDelete {
                        indexSet in
                        indexSet.forEach { index in
                            let word = viewModel.filteredWords[index]
                            viewModel.deleteWord(word)
                        }
                    }
                }
            }
        }
        .navigationTitle(language.name)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Добавить") {
                    viewModel.addWord(
                        Word(
                            languageId: language.id,
                            original: "der Hund",
                            translation: "собака",
                            transcription: "хунд"
                            
                        )
                    )
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Повторять") {
                    showReview = true
                }
            }
        }
        .task {
            viewModel.loadWords(for: language.id)
        }
        .alert("Ошибка", isPresented: .constant(viewModel.errorMessage != nil)) {
            Button("OK") { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .searchable(text: $viewModel.searchText)
        .navigationDestination(isPresented: $showReview) {
            ReviewWordView(language: language)
        }
        
    }
}

#Preview {
    NavigationStack {
        WordListView(language: Language(name: "Немецкий", nativeName: "Deutsch", code: "de", flag: "🇩🇪"))
    }
    .environment(\.dynamicTypeSize, .accessibility5)   // ← имитируем крупный шрифт
}
