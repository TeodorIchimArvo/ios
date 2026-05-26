//
//  PropertyCard.swift
//  DesignSystem
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI

// MARK: - Remote Image Component with Loading States
struct RemotePropertyImage: View {
    let url: URL
    let placeholder: () -> AnyView
    
    init(url: URL, @ViewBuilder placeholder: @escaping () -> some View = { AnyView(PropertyImagePlaceholder()) }) {
        self.url = url
        self.placeholder = { AnyView(placeholder()) }
    }
    
    var body: some View {
        AsyncImage(url: url) { phase in
            switch phase {
            case .empty:
                // Loading state
                placeholder()
            case .success(let image):
                // Success state
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .drawingGroup()
            case .failure:
                // Error state
                placeholder()
            @unknown default:
                placeholder()
            }
        }
    }
}

// MARK: - Property Image Placeholder
struct PropertyImagePlaceholder: View {
    var body: some View {
        ZStack {
            Color.cardOutline.opacity(0.4)
            
            VStack(spacing: 8) {
                Image(systemName: "house.fill")
                    .font(.blinker(size: 40))
                    .foregroundStyle(Color.secondaryGray)
                
                Text("Property Image")
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundStyle(Color.secondaryGray)
            }
        }
        .drawingGroup()
    }
}

// MARK: - Property Card Component
public struct PropertyCard: View {
    @State private var isLiked = false
    @State private var currentImageIndex: Int = 0
    
    private let model: PropertyCardModel
    private let action: PropertyCardAction?
    
    // Computed property for image sources (URLs preferred, fallback to local names)
    private var imageSources: [String] {
        model.imageURLs.isEmpty ? model.imageNames : model.imageURLs
    }
    
    private var imageCount: Int {
        max(imageSources.count, 1)
    }
    
    public init(
        model: PropertyCardModel,
        action: PropertyCardAction? = nil
    ) {
        self.model = model
        self.action = action
    }
    
    // MARK: - Derived

    /// Splits the joined `specifications` string (e.g. "1 Bed | Rented | 1,001 Sq Ft.")
    /// into discrete chips so we can render Figma-spec vertical separators between
    /// each piece instead of relying on ASCII "|" characters.
    private var specificationChips: [String] {
        model.specifications
            .split(separator: "|", omittingEmptySubsequences: true)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }

    public var body: some View {
        Button(action: {
            action?.onCardTapped()
        }) {
            VStack(alignment: .leading, spacing: 0) {
                imageSection

                titleAndSpecsSection
                    .overlay(sectionDivider, alignment: .bottom)

                metricsSection
                    .overlay(sectionDivider, alignment: .bottom)

                priceAndFundingSection
                    .overlay(sectionDivider, alignment: .bottom)

                distanceSection
            }
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(Color.strokeSoft100, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Sections

    private var imageSection: some View {
        ZStack(alignment: .topLeading) {
            TabView(selection: $currentImageIndex) {
                ForEach(0..<imageCount, id: \.self) { index in
                    Group {
                        if index < imageSources.count {
                            let imageSource = imageSources[index]

                            if let url = URL(string: imageSource), imageSource.hasPrefix("http") {
                                RemotePropertyImage(url: url)
                            } else if let image = UIImage(named: imageSource, in: Bundle.module, compatibleWith: nil) {
                                Image(uiImage: image)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .drawingGroup()
                            } else {
                                PropertyImagePlaceholder()
                            }
                        } else {
                            PropertyImagePlaceholder()
                        }
                    }
                    .frame(height: 180)
                    .clipped()
                    .tag(index)
                }
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
            .frame(height: 180)
            .clipShape(UnevenRoundedRectangle(topLeadingRadius: 12, topTrailingRadius: 12))
            .animation(.easeInOut(duration: 0.3), value: currentImageIndex)

            HStack {
                LeafIcon(
                    iconName: model.investmentStrategy.iconName,
                    color: model.investmentStrategy.color,
                    imageOffset: CGPoint(x: -4, y: -2)
                )
                Spacer()
            }

            if imageCount > 1 {
                VStack(spacing: 0) {
                    Spacer()
                    HStack(alignment: .center, spacing: 4) {
                        Spacer()
                        ForEach(0..<imageCount, id: \.self) { index in
                            Circle()
                                .fill(index == currentImageIndex ? Color.white : Color.white.opacity(0.5))
                                .frame(width: 8, height: 8)
                        }
                        Spacer()
                    }
                    .padding(.bottom, 8)
                }
            }
        }
    }

    private var titleAndSpecsSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(model.title)
                .font(.blinkerSemiBold(size: 20))
                .foregroundStyle(Color.textStrong950)
                .multilineTextAlignment(.leading)
                .lineLimit(2)

            HStack(spacing: 5) {
                ForEach(Array(specificationChips.enumerated()), id: \.offset) { index, chip in
                    if index > 0 {
                        specsSeparator
                    }
                    Text(chip)
                        .font(.blinker(size: 12))
                        .foregroundStyle(Color.textSub600)
                }

                if !specificationChips.isEmpty {
                    specsSeparator
                }

                HStack(spacing: 2) {
                    Image.uaeFlag
                        .resizable()
                        .frame(width: 16, height: 16)

                    Text(model.location)
                        .font(.blinker(size: 12))
                        .foregroundStyle(Color.textSub600)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }

    private var metricsSection: some View {
        HStack(alignment: .top, spacing: 6) {
            metricColumn(label: "Expected Net Rental Yield", value: model.netRentalYield, alignment: .leading)
            metricColumn(label: "Capital Appreciation", value: model.capitalAppreciation, alignment: .center)
            metricColumn(label: "5 Year Return", value: model.fiveYearReturn, alignment: .trailing)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }

    private func metricColumn(label: String, value: String, alignment: HorizontalAlignment) -> some View {
        let frameAlignment: Alignment = {
            switch alignment {
            case .leading: return .leading
            case .trailing: return .trailing
            default: return .center
            }
        }()
        let textAlignment: TextAlignment = {
            switch alignment {
            case .leading: return .leading
            case .trailing: return .trailing
            default: return .center
            }
        }()

        return VStack(alignment: alignment, spacing: 2) {
            Text(label)
                .font(.blinker(size: 12))
                .multilineTextAlignment(textAlignment)
                .foregroundStyle(Color.textSoft400)
            Text(value)
                .font(.blinkerSemiBold(size: 16))
                .multilineTextAlignment(textAlignment)
                .foregroundStyle(Color.textStrong950)
        }
        .frame(maxWidth: .infinity, alignment: frameAlignment)
    }

    private var priceAndFundingSection: some View {
        HStack(alignment: .center, spacing: 12) {
            CurrencyText.bold(value: model.price, size: 20, color: .textStrong950)

            Spacer(minLength: 0)

            HStack(alignment: .center, spacing: 12) {
                Text("\(Int(model.fundingPercentage))% \(model.fundingStatusText)")
                    .font(.blinker(size: 12))
                    .foregroundStyle(Color.textSoft400)

                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.successLight)
                        .frame(height: 8)

                    GeometryReader { geometry in
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.statusSuccessGreenAlt)
                            .frame(
                                width: max(0, geometry.size.width * CGFloat(model.fundingPercentage) / 100),
                                height: 8
                            )
                            .animation(.easeInOut(duration: 0.6), value: model.fundingPercentage)
                    }
                    .frame(height: 8)
                }
                .frame(width: 70, height: 8)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }

    private var distanceSection: some View {
        HStack(spacing: 6) {
            Image.locationPin
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 16, height: 16)
                .foregroundStyle(Color.primaryOrange)

            Text(model.distanceFromBurjKhalifa)
                .font(.blinkerSemiBold(size: 12))
                .foregroundStyle(Color.textStrong950)
        }
        .frame(maxWidth: .infinity, minHeight: 32, maxHeight: 32)
        .background(Color.bgSurface800)
    }

    // MARK: - Building blocks

    private var sectionDivider: some View {
        Rectangle()
            .fill(Color.strokeSoft100)
            .frame(height: 1)
    }

    private var specsSeparator: some View {
        Rectangle()
            .fill(Color.strokeSoft200)
            .frame(width: 1, height: 12)
    }
}

