//
//  LanguageListView.swift
//  LinguaFlow
//
//  Created by uluana_roshina on 18.06.2026.
//
import SwiftUI

struct LanguageListView: View {
    @StateObject private var viewModel = DependencyFactory.shared.makeLanguageListViewModel()
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    private func wordInList(language: Language) -> some View {
        Group {
            Text(language.flag)
                .font(.largeTitle)
                .accessibilityHidden(true)
            VStack(alignment: .leading) {
                Text(language.name)
                    .font(.headline)
                Text(language.nativeName)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
    
    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView("Загрузка...")
                } else if viewModel.languages.isEmpty {
                    ContentUnavailableView(
                        "Нет языков",
                        systemImage: "globe",
                        description: Text("Добавьте язык для изучения")
                    )
                } else {
                    List {
                        ForEach(viewModel.languages) { language in
                            NavigationLink(
                                value: language) {
                                    Group {
                                        if dynamicTypeSize >= .accessibility1 {
                                            VStack(spacing: 12) {
                                                wordInList(language: language)
                                            }
                                        } else {
                                            HStack() {
                                                wordInList(language: language)
                                            }
                                        }
                                    }
                                }
                                .accessibilityElement(children: .combine)
                        }
                        .onDelete {
                            indexSet in
                            indexSet.forEach { index in
                                let language = viewModel.languages[index]
                                viewModel.deleteLanguage(language)
                            }
                        }
                    }
                }
                
            }.navigationDestination(for: Language.self){language in
                WordListView(language: language)
            }
        }
        .navigationTitle("Языки")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Добавить") {
                    viewModel.addLanguage(
                        Language(
                            name: "Немецкий",
                            nativeName: "Deutsch",
                            code: "de",
                            flag: "🇩🇪"
                        )
                    )
                }
            }
        }
        .onAppear {
            viewModel.loadLanguages()
        }
        .alert("Ошибка", isPresented: .constant(viewModel.errorMessage != nil)) {
            Button("OK") { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }
}
    
    
