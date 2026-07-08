//
//  Word.swift
//  LinguaFlow
//
//  Created by uluana_roshina on 17.06.2026.
//
import Foundation

struct Word: Identifiable, Codable, Hashable {
    let id: UUID
    let languageId: UUID        // ссылка на Language
    let original: String        // слово на изучаемом языке
    let translation: String     // перевод
    var transcription: String?  // Optional — может не быть
    
    // SM-2 
    var interval: Int = 1
    var repetitions: Int = 0
    var easeFactor: Double = 2.5
    var nextReviewDate: Date = Date()
    
    init(languageId: UUID, original: String, translation: String, transcription: String? = nil) {
        self.id = UUID()
        self.languageId = languageId
        self.original = original
        self.translation = translation
        self.transcription = transcription
        // SM-2 поля получают значения по умолчанию автоматически
    }
}

extension Word {
    init(from entity: WordEntity)  {
        self.id = entity.id ?? UUID()
        self.languageId = entity.languageId ?? UUID()
        self.original = entity.original ?? ""
        self.translation = entity.translation ?? ""
        self.transcription = entity.transcription
        self.interval = Int(entity.interval)
        self.repetitions = Int(entity.repetitions)
        self.easeFactor = entity.easeFactor 
        self.nextReviewDate = entity.nextReviewDate ?? Date()
    }
}
