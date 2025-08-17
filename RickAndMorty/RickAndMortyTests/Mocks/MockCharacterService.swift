//
//  MockCharacterService.swift
//  RickAndMorty
//
//  Created by Reggie Manuel Cabalo on 8/18/25.
//

import Foundation
@testable import RickAndMorty
import SwiftData

// MARK: - Mock Service
final class MockCharacterService: CharacterService {
    private var mockResult: Result<[RMCharacter], Error>

    init(result: Result<[RMCharacter], Error>) {
        self.mockResult = result
    }

    func fetchCharacters(page: Int) async throws -> [RMCharacter] {
        return try mockResult.get()
    }
}

// MARK: - Mock Repository Factory
extension CharacterRepository {
    @MainActor static func makeMock(result: Result<[RMCharacter], Error>) -> CharacterRepository {
        let mockService = MockCharacterService(result: result)
        let dummyContext = try! ModelContainer(for: RMCharacter.self).mainContext
        return CharacterRepository(service: mockService, context: dummyContext)
    }
}
