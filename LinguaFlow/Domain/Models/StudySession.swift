//
//  StudySession.swift
//  LinguaFlow
//
//  Created by uluana_roshina on 17.06.2026.
//
import Foundation

struct StudySession: Identifiable, Codable {
    let id: UUID
    let languageId: UUID
    let date: Date
    let wordsStudied: Int
    let correctAnswers: Int
    
    var accuracy: Double {
        guard wordsStudied > 0 else { return 0 }
        return Double(correctAnswers) / Double(wordsStudied) * 100
    }
    
    init(languageId: UUID, wordsStudied: Int, correctAnswers: Int) {
        self.id = UUID()
        self.languageId = languageId
        self.date = Date()
        self.wordsStudied = wordsStudied
        self.correctAnswers = correctAnswers
    }
}
