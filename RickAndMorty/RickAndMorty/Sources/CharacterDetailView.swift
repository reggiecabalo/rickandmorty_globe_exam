//
//  CharacterDetailView.swift
//  RickAndMorty
//
//  Created by Reggie Manuel Cabalo on 8/18/25.
//

import SwiftUI

struct CharacterDetailView: View {
    let character: RMCharacter

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                CachedAsyncImage(url: URL(string: character.image)) {
                    AnyView(ProgressView())
                }
                .frame(maxHeight: 320)
                .clipShape(RoundedRectangle(cornerRadius: 16))

                Text(character.name).font(.largeTitle).bold()
                Text("\(character.species) • \(character.status)")
                    .font(.title3).foregroundStyle(.secondary)
            }
            .padding()
        }
        .navigationTitle(character.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}
