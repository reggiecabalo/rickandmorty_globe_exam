import XCTest
import SwiftData
@testable import RickAndMorty

// MARK: - Unit Tests
@MainActor
final class CharactersViewModelTests: XCTestCase {
    var sut: CharactersViewModel!   // System Under Test
    var context: ModelContext!

    override func setUp() {
        super.setUp()
        let container = try! ModelContainer(for: RMCharacter.self)
        context = container.mainContext
    }

    override func tearDown() {
        sut = nil
        context = nil
        super.tearDown()
    }



    func testLoadCharacters_failure() async throws {
        // Given
        let repo = CharacterRepository.makeMock(result: .failure(URLError(.badServerResponse)))
        sut = CharactersViewModel(repository: repo, context: context)

        // When
        await sut.loadCharacters()

        // Then
        XCTAssertTrue(sut.characters.isEmpty)
        XCTAssertNotNil(sut.errorMessage)
        XCTAssertFalse(sut.isLoading)
    }

    func testFilteredCharacters_byStatus() async throws {
        // Given
        let mockCharacters = [
            RMCharacter(id: 1, name: "Rick", status: "Alive", species: "Human", image: "rick.png"),
            RMCharacter(id: 2, name: "Birdperson", status: "Dead", species: "Alien", image: "bird.png")
        ]
        let repo = CharacterRepository.makeMock(result: .success(mockCharacters))
        sut = CharactersViewModel(repository: repo, context: context)

        // When
        sut.characters = mockCharacters
        sut.filterStatus = "Alive"

        // Then
        XCTAssertEqual(sut.filteredCharacters.count, 1)
        XCTAssertEqual(sut.filteredCharacters.first?.name, "Rick")
    }
}

