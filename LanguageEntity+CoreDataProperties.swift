//
//  LanguageEntity+CoreDataProperties.swift
//  LinguaFlow
//
//  Created by uluana_roshina on 05.07.2026.
//
//

public import Foundation
public import CoreData


public typealias LanguageEntityCoreDataPropertiesSet = NSSet

extension LanguageEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<LanguageEntity> {
        return NSFetchRequest<LanguageEntity>(entityName: "LanguageEntity")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var name: String?
    @NSManaged public var nativeName: String?
    @NSManaged public var code: String?
    @NSManaged public var flag: String?

}

extension LanguageEntity : Identifiable {

}
