//
//  Image+Converter.swift
//  Arvo
//
//  Created by Farid Shabonov on 13.10.2025.
//

import SwiftUI


extension Image {
    @MainActor func convertImageToUIImage(size: CGSize = CGSize(width: 16, height: 16)) -> UIImage? {
        let renderer = ImageRenderer(
            content: self
                .resizable()
                .frame(width: size.width, height: size.height)
        )
        renderer.scale = UIScreen.main.scale
        return renderer.uiImage
    }
}
