//
//  StorageError.swift
//  LinguaFlow
//
//  Created by uluana_roshina on 17.06.2026.
//
import Foundation

enum StorageError: LocalizedError {
    case notFound
    case saveFailed
    case deleteFailed
    
    var errorDescription: String? {
        switch self {
        case .notFound:     return "Элемент не найден"
        case .saveFailed:   return "Не удалось сохранить"
        case .deleteFailed: return "Не удалось удалить"
        }
    }
}
