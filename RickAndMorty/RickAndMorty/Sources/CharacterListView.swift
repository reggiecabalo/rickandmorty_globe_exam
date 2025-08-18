//
//  CharacterListView.swift
//  RickAndMorty
//
//  Created by Reggie Manuel Cabalo on 8/18/25.
//

import SwiftUI
import SwiftData

struct CharacterListView: View {
    @Environment(\.modelContext) private var context
    @StateObject private var vm: CharactersViewModel

    init() {
    
        let placeholderContainer = try! ModelContainer(for: RMCharacter.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let placeholderRepo = CharacterRepository(service: AlamofireCharacterService(), context: ModelContext(placeholderContainer))
        _vm = StateObject(wrappedValue: CharactersViewModel(repository: placeholderRepo, context: ModelContext(placeholderContainer)))
    }

    var body: some View {
        NavigationStack {
            Group {
                if vm.filteredCharacters.isEmpty {
                    VStack(spacing: 12) {
                        if vm.isLoading { ProgressView("Loading…") }
                        else { Text("No characters yet").foregroundStyle(.secondary) }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List(vm.filteredCharacters,  id: \.id) { character in
                        NavigationLink {
                            CharacterDetailView(character: character)
                        } label: {
                            HStack(spacing: 12) {
                                CachedAsyncImage(url: URL(string: character.image)) {
                                    AnyView(ProgressView())
                                }
                                .frame(width: 56, height: 56)
                                .clipShape(Circle())
                                .scaledToFill()

                                VStack(alignment: .leading) {
                                    Text(character.name).font(.headline)
                                    Text("\(character.species) • \(character.status)")
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .task { await vm.loadNextPageIfNeeded(currentItem: character) }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Rick & Morty")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { statusPicker }
                ToolbarItem(placement: .topBarTrailing) { speciesMenu }
            }
            .searchable(text: $vm.searchQuery, placement: .navigationBarDrawer(displayMode: .always))
            .onAppear { Task { await vm.initialLoadIfNeeded() } }
            .task {
                        await vm.initialLoadIfNeeded()
                    }
            .alert("Notice", isPresented: Binding(get: { vm.errorMessage != nil },
                                                 set: { _ in vm.errorMessage = nil })) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(vm.errorMessage ?? "")
            }
        }
    }

    private var statusPicker: some View {
        Picker("Status", selection: $vm.filterStatus) {
            Text("All").tag("All")
            Text("Alive").tag("Alive")
            Text("Dead").tag("Dead")
            Text("unknown").tag("unknown")
        }
        .pickerStyle(.segmented)
        .frame(maxWidth: 280)
    }

    private var speciesMenu: some View {
        Menu {
            Picker("Species", selection: $vm.filterSpecies) {
                ForEach(vm.uniqueSpecies, id: \.self) { sp in
                    Text(sp).tag(sp)
                }
            }
        } label: {
            Label("Species", systemImage: "line.3.horizontal.decrease.circle")
        }
    }
}
