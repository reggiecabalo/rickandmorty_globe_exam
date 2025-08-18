//
//  ImageCaching.swift
//  RickAndMorty
//
//  Created by Reggie Manuel Cabalo on 8/18/25.
//

import SwiftUI

final class ImageCache {
    static let shared = ImageCache()
    private init() {}

    private var cache = NSCache<NSString, UIImage>()

    func image(forKey key: String) -> UIImage? {
        cache.object(forKey: NSString(string: key))
    }

    func setImage(_ image: UIImage, forKey key: String) {
        cache.setObject(image, forKey: NSString(string: key))
    }
}
