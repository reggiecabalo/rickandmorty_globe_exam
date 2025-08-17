//
//  APIService.swift
//  RickAndMorty
//
//  Created by Reggie Manuel Cabalo on 8/18/25.
//

import Foundation
import Alamofire

protocol CharacterService {
    func fetchCharacters(page: Int) async throws -> [RMCharacter]
}

struct AlamofireCharacterService: CharacterService {
    func fetchCharacters(page: Int) async throws -> [RMCharacter] {
        let url = "https://rickandmortyapi.com/api/character?page=\(page)"
        let response = try await AF.request(url).serializingDecodable(CharacterResponse.self).value
        return response.results.map {
            RMCharacter(id: $0.id,
                        name: $0.name,
                        status: $0.status,
                        species: $0.species,
                        image: $0.image)
        }
    }
}

// API Response DTOs
struct CharacterResponse: Codable {
    let results: [CharacterDTO]
}
struct CharacterDTO: Codable {
    let id: Int
    let name: String
    let status: String
    let species: String
    let image: String
}
