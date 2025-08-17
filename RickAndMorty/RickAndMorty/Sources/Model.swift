//
//  Model.swift
//  RickAndMorty
//
//  Created by Reggie Manuel Cabalo on 8/18/25.
//

import SwiftData

@Model
final class RMCharacter: Identifiable {
    @Attribute(.unique) var id: Int
    var name: String
    var status: String
    var species: String
    var image: String

    init(id: Int, name: String, status: String, species: String, image: String) {
        self.id = id
        self.name = name
        self.status = status
        self.species = species
        self.image = image
    }
}



