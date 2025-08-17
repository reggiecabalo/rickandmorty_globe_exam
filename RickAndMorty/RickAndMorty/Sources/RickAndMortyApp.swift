//
//  RickAndMortyApp.swift
//  RickAndMorty
//
//  Created by Reggie Manuel Cabalo on 8/18/25.
//

import SwiftUI
import SwiftData

@main
struct RickAndMortyApp: App {
    var body: some Scene {
        WindowGroup {
            CharacterListView()
        }
        .modelContainer(for: RMCharacter.self)
    }
}   
