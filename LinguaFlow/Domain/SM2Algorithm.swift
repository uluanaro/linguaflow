//
//  SM2Algorithm.swift
//  LinguaFlow
//
//  Created by uluana_roshina on 18.06.2026.
//
import Foundation

struct SM2Algorithm {
    
    // quality: оценка пользователя
    // 0 — не знаю
    // 1 — сложно
    // 2 — знаю
    static func calculate(word: Word, quality: Int) -> Word {
        var updated = word
        
        if quality < 1 {
            // Ошибка — сбрасываем прогресс:
            updated.repetitions = 0
            updated.interval = 1
        } else {
            // Правильный ответ — увеличиваем интервал:
            switch updated.repetitions {
            case 0:  updated.interval = 1
            case 1:  updated.interval = 6
            default: updated.interval = Int(Double(updated.interval) * updated.easeFactor)
            }
            updated.repetitions += 1
        }
        
        // Обновляем коэффициент лёгкости:
        let newEase = updated.easeFactor + 0.1 - Double(2 - quality) * (0.08 + Double(2 - quality) * 0.02)
        updated.easeFactor = max(1.3, newEase)
        
        // Следующее повторение через interval дней:
        updated.nextReviewDate = Calendar.current.date(
            byAdding: .day,
            value: updated.interval,
            to: Date()
        ) ?? Date()
        
        return updated
    }
}
