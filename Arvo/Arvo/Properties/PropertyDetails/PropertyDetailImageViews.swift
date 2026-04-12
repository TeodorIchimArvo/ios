//
//  PropertyDetailImageViews.swift
//  Arvo
//
//  Created by Farid Shabonov on 21.02.2026.
//

import DesignSystem
import SwiftUI

// MARK: - Remote Detail Image

struct RemoteDetailImage: View {
    let url: URL

    var body: some View {
        AsyncImage(url: url) { phase in
            switch phase {
            case .empty:
                DetailImagePlaceholder()
            case .success(let image):
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .drawingGroup()
            case .failure:
                DetailImagePlaceholder()
            @unknown default:
                DetailImagePlaceholder()
            }
        }
    }
}

// MARK: - Detail Image Placeholder

struct DetailImagePlaceholder: View {
    var body: some View {
        ZStack {
            Color.cardOutline.opacity(0.4)

            VStack(spacing: 12) {
                Image(systemName: "house.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(Color.secondaryGray)

                Text("Property Image")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(Color.secondaryGray)
            }
        }
        .drawingGroup()
    }
}

// MARK: - Property Detail Image Carousel

struct PropertyDetailImageCarouselView: View {
    let images: [String]
    @Binding var selectedImageIndex: Int

    private var imageCount: Int { max(images.count, 1) }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            TabView(
                selection: Binding(
                    get: { selectedImageIndex },
                    set: { newValue in
                        let maxIndex = max(imageCount - 1, 0)
                        selectedImageIndex = min(max(newValue, 0), maxIndex)
                    }
                )
            ) {
                if images.isEmpty {
                    DetailImagePlaceholder()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .clipped()
                        .ignoresSafeArea(edges: .all)
                        .tag(0)
                } else {
                    ForEach(0..<images.count, id: \.self) { index in
                        let urlString = images[index]
                        if !urlString.isEmpty, let url = URL(string: urlString) {
                            RemoteDetailImage(url: url)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .clipped()
                                .ignoresSafeArea(edges: .all)
                                .tag(index)
                        } else {
                            DetailImagePlaceholder()
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .clipped()
                                .ignoresSafeArea(edges: .all)
                                .tag(index)
                        }
                    }
                }
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
            .ignoresSafeArea(edges: .all)

            if imageCount > 1 {
                Text("\(selectedImageIndex + 1) / \(imageCount)")
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.black.opacity(0.5))
                    .cornerRadius(20)
                    .padding(.trailing, 20)
                    .padding(.bottom, 70)
            }
        }
    }
}
