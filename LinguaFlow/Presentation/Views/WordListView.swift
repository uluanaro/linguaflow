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
                        HStack {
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
