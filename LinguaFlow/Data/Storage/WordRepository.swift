//
//  WordRepository.swift
//  LinguaFlow
//
//  Created by uluana_roshina on 17.06.2026.
//
import Foundation
import CoreData

final class WordRepository: WordRepositoryProtocol {
    private let context: NSManagedObjectContext
    init(context: NSManagedObjectContext) {
        self.context = context
    }
    
    
    public func update(_ entity: WordEntity, from word: Word) {
        entity.id = word.id
        entity.languageId = word.languageId
        entity.original = word.original
        entity.translation = word.translation
        entity.transcription = word.transcription
        entity.nextReviewDate = word.nextReviewDate
        entity.interval = Int16(word.interval)
        entity.repetitions = Int16(word.repetitions)
        entity.easeFactor = word.easeFactor
    }
    
    func fetchWords(for languageId: UUID) throws -> [Word] {
        let request = WordEntity.fetchRequest()
        request.predicate = NSPredicate(format: "languageId == %@", languageId as CVarArg)
        let entities = try context.fetch(request)
        return entities.map{Word(from: $0)}
    }
    
    func save(_ word: Word) throws {
        let entity = WordEntity(context: context)
        update(entity, from: word)
        try context.save()
    }
    
    func update(_ word: Word) throws {
        let request = WordEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", word.id as CVarArg)
        guard let entity = try context.fetch(request).first else {
            throw StorageError.notFound  
        }
        update(entity, from: word)
        try context.save()
        }
    
    func delete(_ word: Word) throws {
        let request = WordEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", word.id as CVarArg)
        guard let entity = try context.fetch(request).first else {
            throw StorageError.notFound
        }
        context.delete(entity)
        try context.save()
    }
    
    func fetchDueWords(for languageId: UUID) -> [Word] {
            let request = WordEntity.fetchRequest()
        request.predicate = NSPredicate(format: "languageId == %@ AND nextReviewDate <= %@",
                                        languageId as CVarArg,
                                        Date() as CVarArg)
            guard let entities = try? context.fetch(request) else {
                return []
            }
            return entities.map{ Word(from: $0)}
        }
    }

