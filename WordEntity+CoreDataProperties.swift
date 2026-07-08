//
//  WordEntity+CoreDataProperties.swift
//  LinguaFlow
//
//  Created by uluana_roshina on 05.07.2026.
//
//

public import Foundation
public import CoreData


public typealias WordEntityCoreDataPropertiesSet = NSSet

extension WordEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<WordEntity> {
        return NSFetchRequest<WordEntity>(entityName: "WordEntity")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var languageId: UUID?
    @NSManaged public var original: String?
    @NSManaged public var translation: String?
    @NSManaged public var transcription: String?
    @NSManaged public var interval: Int16
    @NSManaged public var repetitions: Int16
    @NSManaged public var easeFactor: Double
    @NSManaged public var nextReviewDate: Date?

}

extension WordEntity : Identifiable {

}
