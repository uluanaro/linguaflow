//
//  LanguageRepository.swift
//  LinguaFlow
//
//  Created by uluana_roshina on 18.06.2026.
//
import Foundation
import CoreData


final class LanguageRepository: LanguageRepositoryProtocol {
    private let context: NSManagedObjectContext
    init(context: NSManagedObjectContext) {
        self.context = context
    }
    
    public func update(_ entity: LanguageEntity, from language: Language) {
        entity.id = language.id
        entity.name = language.name
        entity.nativeName = language.nativeName
        entity.code = language.code
        entity.flag = language.flag
    }
    
    func fetchAll() throws -> [Language] {
        let request = LanguageEntity.fetchRequest()
        let entities = try context.fetch(request)
        return entities.map{ Language(from: $0)}
    }
    func save(_ language: Language) throws {
        let entity = LanguageEntity(context: context)
        update(entity, from: language)
        try context.save()
    }
    func delete(_ language: Language) throws {
        let request = LanguageEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", language.id as CVarArg)
        guard let entity = try context.fetch(request).first else { return }
        context.delete(entity)
        try context.save()
    }
}

