
//
//  CharacterRepositoryTests.swift
//  RickAndMortyTests
//
//  Created by Reggie Manuel Cabalo on 8/18/25.
//

import XCTest
import SwiftData
@testable import RickAndMorty


// MARK: - Tests
final class CharacterRepositoryTests: XCTestCase {

    var context: ModelContext!
    var container: ModelContainer!

    override func setUpWithError() throws {
        try super.setUpWithError()
        // In-memory SwiftData container
        container = try ModelContainer(for: RMCharacter.self,
                                       configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        context =  ModelContext(container)
    }

    override func tearDownWithError() throws {
        container = nil
        context = nil
        try super.tearDownWithError()
    }

    func testLoadCharacters_insertsNewOnes() async throws {
        // Given
        let characters = [
            RMCharacter(id: 1, name: "Rick", status: "Alive", species: "Human", image: "rick.png"),
            RMCharacter(id: 2, name: "Morty", status: "Alive", species: "Human", image: "morty.png")
        ]
        let repo = CharacterRepository(
            service: MockCharacterService(result: .success(characters)),
            context: context
        )

        // When
        let result = try await repo.loadCharacters(page: 1)

        // Then
        XCTAssertEqual(result.count, 2)
        let fetchAll = try context.fetch(FetchDescriptor<RMCharacter>())
        XCTAssertEqual(fetchAll.count, 2)
    }

    func testLoadCharacters_updatesExistingOnes() async throws {
        // Given initial character
        let original = RMCharacter(id: 1, name: "Rick", status: "Alive", species: "Human", image: "old.png")
        context.insert(original)
        try context.save()

        // Update with new data for same ID
        let updated = RMCharacter(id: 1, name: "Rick Sanchez", status: "Dead", species: "Human", image: "new.png")
        let repo = CharacterRepository(
            service: MockCharacterService(result: .success([updated])),
            context: context
        )

        // When
        let result = try await repo.loadCharacters(page: 1)

        // Then
        XCTAssertEqual(result.first?.name, "Rick Sanchez")

        let fetch = try context.fetch(FetchDescriptor<RMCharacter>())
        XCTAssertEqual(fetch.count, 1)
        XCTAssertEqual(fetch.first?.image, "new.png")
    }

    func testLoadCharacters_propagatesError() async throws {
        // Given
        enum TestError: Error { case network }
        let repo = CharacterRepository(
            service: MockCharacterService(result: .failure(TestError.network)),
            context: context
        )

        // When / Then
        do {
            _ = try await repo.loadCharacters(page: 1)
            XCTFail("Expected error not thrown")
        } catch {
            // success if error is thrown
        }
    }
}
