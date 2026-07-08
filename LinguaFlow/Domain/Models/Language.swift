//
//  Language.swift
//  LinguaFlow
//
//  Created by uluana_roshina on 17.06.2026.
//
import Foundation

struct Language: Identifiable, Codable, Hashable {
    let id: UUID
    let name: String
    let nativeName: String
    let code: String
    let flag: String
    
    init(name: String, nativeName: String, code: String, flag: String) {
            self.id = UUID()
            self.name = name
            self.nativeName = nativeName
            self.code = code
            self.flag = flag
        }
}

extension Language {
    init(from entity: LanguageEntity) {
        self.id = entity.id ?? UUID()
        self.name = entity.name ?? ""
        self.nativeName = entity.nativeName ?? ""
        self.code = entity.code ?? ""
        self.flag = entity.flag ?? ""
    }
}
