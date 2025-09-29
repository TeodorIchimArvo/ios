//
//  PropertyCard.swift
//  DesignSystem
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI

// MARK: - Property Card Component
public struct PropertyCard: View {
    @State private var isLiked = false
    @State private var currentImageIndex: Int = 0
    
    private let model: PropertyCardModel
    private let action: PropertyCardAction?
    
    public init(
        model: PropertyCardModel,
        action: PropertyCardAction? = nil
    ) {
        self.model = model
        self.action = action
    }
    
    public var body: some View {
        Button(action: {
            action?.onCardTapped()
        }) {
            VStack(alignment: .leading, spacing: 0) {
                // Property Image Section
                ZStack(alignment: .topLeading) {
                    // Swipeable Property Images
                    TabView(selection: $currentImageIndex) {
                        ForEach(0..<max(model.imageNames.count, 1), id: \.self) { index in
                            if index < model.imageNames.count {
                                // Try to load the actual image, fallback to placeholder if not found
                                Group {
                                    if let image = UIImage(named: model.imageNames[index], in: Bundle.module, compatibleWith: nil) {
                                        Image(uiImage: image)
                                            .resizable()
                                            .aspectRatio(contentMode: .fill)
                                    } else {
                                        // Fallback placeholder if image not found
                                        ZStack {
                                            Color.filterLightGray
                                            
                                            VStack(spacing: 8) {
                                                Image(systemName: "house.fill")
                                                    .font(.system(size: 40))
                                                    .foregroundStyle(Color.secondaryGray)
                                                
                                                Text("Property Image")
                                                    .font(.system(size: 14, weight: .medium))
                                                    .foregroundStyle(Color.secondaryGray)
                                            }
                                        }
                                    }
                                }
                                .frame(height: 200)
                                .clipped()
                                .tag(index)
                            } else {
                                // Fallback placeholder image
                                ZStack {
                                    Color.filterLightGray
                                    
                                    VStack(spacing: 8) {
                                        Image(systemName: "house.fill")
                                            .font(.system(size: 40))
                                            .foregroundStyle(Color.secondaryGray)
                                        
                                        Text("Property Image")
                                            .font(.system(size: 14, weight: .medium))
                                            .foregroundStyle(Color.secondaryGray)
                                    }
                                }
                                .frame(height: 200)
                                .clipped()
                                .tag(index)
                            }
                        }
                    }
                    .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                    .frame(height: 200)
                    
                    // Investment Strategy Icon - Top Left
                    VStack {
                        HStack {
                            Image(model.investmentStrategy.iconName, bundle: Bundle.module)
                                .resizable()
                                .frame(width: 16, height: 16)
                                .foregroundStyle(.white)
                                .padding(6)
                                .background(model.investmentStrategy.color)
                                .cornerRadius(6)
                            
                            Spacer()
                        }
                        .padding(.top, 12)
                        .padding(.leading, 12)
                        
                        Spacer()
                    }
                    
                    // Image Pagination Dots - Bottom Center
                    VStack(spacing: 0) {
                        Spacer()
                        
                        HStack(alignment: .center, spacing: 4) {
                            Spacer()

                            ForEach(0..<max(model.imageNames.count, 1), id: \.self) { index in
                                Circle()
                                    .fill(index == currentImageIndex ? Color.white : Color.white.opacity(0.5))
                                    .frame(width: 6, height: 6)
                            }

                            Spacer()
                        }
                        .padding(.bottom, 12)
                    }
                }
                
                // Property Details Section
                VStack(alignment: .leading, spacing: 0) {
                    // Property Title and Like Button Row
                    HStack(alignment: .top) {
                        Text(model.title)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(Color.darkGray)
                            .multilineTextAlignment(.leading)
                            .lineLimit(2)
                        
                        Spacer()

                        // Like Button
                        VStack {
                            HStack {
                                Spacer()

                                Button(action: {
                                    isLiked.toggle()
                                    action?.onLikeTapped()
                                }) {
                                    HStack(spacing: 4) {
                                        Image(systemName: isLiked ? "heart.fill" : "heart")
                                            .foregroundStyle(isLiked ? .red : .white)
                                            .font(.system(size: 12, weight: .medium))

                                        Text("\(model.likesCount)")
                                            .font(.system(size: 12, weight: .medium))
                                            .foregroundStyle(.white)
                                    }
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color.primaryOrange)
                                    .cornerRadius(12)
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(.top, 8)

                            Spacer()
                        }
                    }
                    .padding(.top, 8)
                    .padding(.bottom, 12)
                    
                    // Property Specifications with UAE Flag
                    HStack(spacing: 8) {
                        Text(model.specifications)
                            .font(.system(size: 14, weight: .regular))
                            .foregroundStyle(Color.darkGray)
                        
                        // UAE Flag Icon
                        Image(systemName: "flag.fill")
                            .foregroundStyle(Color.primaryOrange)
                            .font(.system(size: 12))
                        
                        Text(model.location)
                            .font(.system(size: 14, weight: .regular))
                            .foregroundStyle(Color.darkGray)
                    }
                    .padding(.bottom, 16)
                    
                    // Separator Line
                    Rectangle()
                        .fill(Color.filterLightGray)
                        .frame(height: 1)
                        .padding(.bottom, 16)
                    
                    // Financial Metrics - Two Rows
                    VStack(alignment: .leading, spacing: 4) {
                        // Metric Labels Row
                        HStack(spacing: 8) {
                            Text("Net Rental Yield")
                                .font(.system(size: 12, weight: .regular))
                                .multilineTextAlignment(.leading)
                                .foregroundStyle(Color.darkGray)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            Text("Capital Appreciation")
                                .font(.system(size: 12, weight: .regular))
                                .multilineTextAlignment(.center)
                                .foregroundStyle(Color.darkGray)
                                .frame(maxWidth: .infinity, alignment: .center)

                            Text("5 Year Return")
                                .font(.system(size: 12, weight: .regular))
                                .multilineTextAlignment(.trailing)
                                .foregroundStyle(Color.darkGray)
                                .frame(maxWidth: .infinity, alignment: .trailing)
                        }
                        
                        // Metric Values Row
                        HStack(spacing: 8) {
                            Text(model.netRentalYield)
                                .font(.system(size: 16, weight: .bold))
                                .multilineTextAlignment(.leading)
                                .foregroundStyle(Color.filterGreen)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            Text(model.capitalAppreciation)
                                .font(.system(size: 16, weight: .bold))
                                .multilineTextAlignment(.center)
                                .foregroundStyle(Color.filterTeal)
                                .frame(maxWidth: .infinity, alignment: .center)

                            Text(model.fiveYearReturn)
                                .font(.system(size: 16, weight: .bold))
                                .multilineTextAlignment(.trailing)
                                .foregroundStyle(Color.primaryOrange)
                                .frame(maxWidth: .infinity, alignment: .trailing)
                        }
                    }
                    .padding(.bottom, 16)
                    
                    // Separator Line
                    Rectangle()
                        .fill(Color.filterLightGray)
                        .frame(height: 1)
                        .padding(.bottom, 16)
                    
                    // Price and Funding Section
                    HStack(alignment: .center) {
                        Text(String(model.price))
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(Color.darkGray)

                        Spacer()

                        HStack(alignment: .center, spacing: 8) {
                            Text("\(Int(model.fundingPercentage))% \(model.fundingStatusText)")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(Color.darkGray)

                            // Funding Progress Bar
                            GeometryReader { geometry in
                                ZStack(alignment: .leading) {
                                    RoundedRectangle(cornerRadius: 2)
                                        .fill(Color.filterLightGray)
                                        .frame(height: 4)

                                    RoundedRectangle(cornerRadius: 2)
                                        .fill(Color.filterGreen)
                                        .frame(
                                            width: geometry.size.width * CGFloat(model.fundingPercentage) / 100,
                                            height: 4
                                        )
                                        .animation(.easeInOut(duration: 0.6), value: model.fundingPercentage)
                                }
                            }
                            .frame(width: 60, height: 4)
                        }
                    }
                    .padding(.bottom, 16)
                    
                    // Separator Line
                    Rectangle()
                        .fill(Color.filterLightGray)
                        .frame(height: 1)
                        .padding(.bottom, 16)
                    
                    // Location Section
                    HStack(spacing: 4) {
                        Image(systemName: "location.fill")
                            .foregroundStyle(Color.destructiveRed)
                            .font(.system(size: 12))
                        
                        Text(model.distanceFromBurjKhalifa)
                            .font(.system(size: 12, weight: .regular))
                            .foregroundStyle(Color.darkGray)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
            }
            .background(Color.white)
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }
}

