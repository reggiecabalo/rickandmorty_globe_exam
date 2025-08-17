//
//  CharactersViewModel.swift
//  RickAndMorty
//
//  Created by Reggie Manuel Cabalo on 8/18/25.
//

import SwiftUI
import SwiftData

@MainActor
final class CharactersViewModel: ObservableObject {
    @Published var characters: [RMCharacter] = []
    @Published var searchQuery: String = ""
    @Published var filterStatus: String = "All"
    @Published var filterSpecies: String = "All"
    @Published var errorMessage: String?
    @Published var isLoading = false

    private var repository: CharacterRepository
    private var context: ModelContext
    private(set) var hasRealContext = false
    private var currentPage = 1

    init(repository: CharacterRepository, context: ModelContext) {
        self.repository = repository
        self.context = context
    }

    func replaceDependencies(repository: CharacterRepository, context: ModelContext) {
        self.repository = repository
        self.context = context
        self.hasRealContext = true
    }

    var filteredCharacters: [RMCharacter] {
        characters.filter { char in
            (filterStatus == "All" || char.status == filterStatus) &&
            (filterSpecies == "All" || char.species == filterSpecies) &&
            (searchQuery.isEmpty || char.name.localizedCaseInsensitiveContains(searchQuery))
        }
    }

    var uniqueSpecies: [String] {
        Array(Set(characters.map { $0.species })).sorted()
    }

    func initialLoadIfNeeded() async {
        guard characters.isEmpty else { return }
        await loadCharacters()
    }
    
    
    func loadCharacters() async {
        isLoading = true
        defer { isLoading = false }

        do {
            let newChars = try await repository.loadCharacters(page: currentPage)
            characters.append(contentsOf: newChars)
            currentPage += 1
        } catch {
            errorMessage = "Failed to load characters: \(error.localizedDescription)"
        }
    }

    func loadNextPageIfNeeded(currentItem: RMCharacter) async {
        guard let last = characters.last else { return }
        if currentItem.id == last.id {
            await loadCharacters()
        }
    }
}

