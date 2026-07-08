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
    
    var body: some View {
        Group {
            if let word = viewModel.currentWord {
                VStack(spacing: 24) {
                    Spacer()
                    
                    Text(word.original)
                        .font(.system(size: 40, weight: .bold))
                    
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
                        
                        Spacer()
                        HStack(spacing: 12) {
                            Button("Не помню") { viewModel.submitReview(quality: 0) }
                                .buttonStyle(.borderedProminent)
                                .tint(.red)
                            Button("Трудно") { viewModel.submitReview(quality: 3) }
                                .buttonStyle(.borderedProminent)
                                .tint(.orange)
                            Button("Легко") { viewModel.submitReview(quality: 5) }
                                .buttonStyle(.borderedProminent)
                                .tint(.green)
                        }
                    } else {
                        Spacer()
                        Button("Показать перевод") {
                            viewModel.revealAnswer()
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                    }
                    
                    Spacer()
                }
                .padding()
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
