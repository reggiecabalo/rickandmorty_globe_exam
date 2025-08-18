
//
//  Repository.swift
//  RickAndMorty
//
//  Created by Reggie Manuel Cabalo on 8/18/25.
//

import Foundation
import SwiftData


final class CharacterRepository {
    private let service: CharacterService
    private let context: ModelContext

    init(service: CharacterService, context: ModelContext) {
        self.service = service
        self.context = context
    }
    
    
    func loadCharacters(page: Int) async throws -> [RMCharacter] {
        let models = try await service.fetchCharacters(page: page)

        for model in models {
            let targetId = model.id
            
            let fetch = FetchDescriptor<RMCharacter>(
                predicate: #Predicate { character in
                    character.id == targetId
                }
            )
            
            if let existing = try context.fetch(fetch).first {
                existing.name = model.name
                existing.status = model.status
                existing.species = model.species
                existing.image = model.image
            } else {
                context.insert(model)
            }
        }


        try context.save()
        return models
    }
}
