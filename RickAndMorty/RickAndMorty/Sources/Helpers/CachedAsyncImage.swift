//
//  AsyncImage.swift
//  RickAndMorty
//
//  Created by Reggie Manuel Cabalo on 8/18/25.
//

import Foundation
import SwiftUI

struct CachedAsyncImage: View {
    let url: URL?
    let placeholder: () -> AnyView

    init(url: URL?, @ViewBuilder placeholder: @escaping () -> AnyView = { AnyView(ProgressView()) }) {
        self.url = url
        self.placeholder = placeholder
    }

    @State private var loadedImage: UIImage?

    var body: some View {
        if let image = loadedImage {
            Image(uiImage: image)
                .resizable()
        } else {
            placeholder()
                .task {
                    await loadImage()
                }
        }
    }

    private func loadImage() async {
        guard let url = url else { return }

        if let cached = ImageCache.shared.image(forKey: url.absoluteString) {
            loadedImage = cached
            return
        }

        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            if let uiImage = UIImage(data: data) {
                ImageCache.shared.setImage(uiImage, forKey: url.absoluteString)
                loadedImage = uiImage
            }
        } catch {
            print("Failed to load image: \(error)")
        }
    }
}
