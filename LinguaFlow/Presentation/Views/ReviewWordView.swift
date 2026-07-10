//
//  ReviewWordView.swift
//  LinguaFlow
//
//  Created by uluana_roshina on 06.07.2026.
//
import SwiftUI

struct ReviewWordView: View {
    let language: Language
    @StateObject private var viewModel = DependencyFactory.shared.makeReviewWordViewModel()
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    private func assessmentButtons() -> some View {
        Group {
            Button("Не помню") { viewModel.submitReview(quality: 0) }
                .buttonStyle(.borderedProminent)
                .tint(.red)
                .accessibilityHint("Слово вернётся к повторению завтра")
            Button("Трудно") { viewModel.submitReview(quality: 3) }
                .buttonStyle(.borderedProminent)
                .tint(.orange)
                .accessibilityHint("Слово вернётся через несколько дней")
            Button("Легко") { viewModel.submitReview(quality: 5) }
                .buttonStyle(.borderedProminent)
                .tint(.green)
                .accessibilityHint("Слово вернётся через неделю")
        }
    }
    
    var body: some View {
        Group {
            if let word = viewModel.currentWord {
                ScrollView {
                    VStack(spacing: 24) {
                        
                        Text(word.original)
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        if viewModel.isAnswerRevealed {
                            VStack(spacing: 8) {
                                Text(word.translation)
                                    .font(.title2)
                                if let transcription = word.transcription, !transcription.isEmpty {
                                    Text(transcription)
                                        .font(.body)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            if let explanation = viewModel.aiExplanation {
                                Text(explanation)
                                    .font(.callout)
                                    .padding()
                                    .background(Color.gray.opacity(0.1))
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                            Button {
                                Task { await viewModel.explainWord() }
                            } label: {
                                if viewModel.isLoading {
                                    ProgressView()
                                } else {
                                    Label("Объяснить", systemImage: "sparkles")
                                }
                            }
                            .buttonStyle(.bordered)
                            .accessibilityLabel("Объяснить слово")
                            .accessibilityHint("Откроет AI-объяснение")
                            
                            Group{
                                if dynamicTypeSize >= .accessibility1 {
                                    VStack(spacing: 12) {
                                        assessmentButtons()
                                    }
                                } else {
                                    HStack {
                                        assessmentButtons()
                                    }
                                }
                            }
                        } else {
                            Button("Показать перевод") {
                                viewModel.revealAnswer()
                            }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.large)
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                }
            } else {
                ContentUnavailableView(
                    "Всё повторено!",
                    systemImage: "checkmark.circle",
                    description: Text("Нет слов для повторения сейчас")
                )
            }
        }
        .navigationTitle("Повторение")
        .task {
            viewModel.loadDueWords(for: language)
        }
    }
}
#Preview("Обычный шрифт") {
    NavigationStack {
        ReviewWordView(language: Language(
            name: "Немецкий",
            nativeName: "Deutsch",
            code: "de",
            flag: "🇩🇪"
        ))
    }
}

#Preview("Крупный шрифт") {
    NavigationStack {
        ReviewWordView(language: Language(
            name: "Немецкий",
            nativeName: "Deutsch",
            code: "de",
            flag: "🇩🇪"
        ))
    }
    .environment(\.dynamicTypeSize, .accessibility5)
}
