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
                                            .drawingGroup()
                                    } else {
                                        // Fallback placeholder if image not found
                                        ZStack {
                                            Color.cardOutline.opacity(0.4)

                                            VStack(spacing: 8) {
                                                Image(systemName: "house.fill")
                                                    .font(.system(size: 40))
                                                    .foregroundStyle(Color.secondaryGray)
                                                
                                                Text("Property Image")
                                                    .font(.system(size: 14, weight: .medium))
                                                    .foregroundStyle(Color.secondaryGray)
                                            }
                                        }
                                        .drawingGroup()
                                    }
                                }
                                .frame(height: 200)
                                .tag(index)
                            } else {
                                // Fallback placeholder image
                                ZStack {
                                    Color.cardOutline.opacity(0.4)

                                    VStack(spacing: 8) {
                                        Image(systemName: "house.fill")
                                            .font(.system(size: 40))
                                            .foregroundStyle(Color.secondaryGray)
                                        
                                        Text("Property Image")
                                            .font(.system(size: 14, weight: .medium))
                                            .foregroundStyle(Color.secondaryGray)
                                    }
                                }
                                .drawingGroup()
                                .frame(height: 200)
                                .tag(index)
                            }
                        }
                    }
                    .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                    .frame(height: 200)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .animation(.easeInOut(duration: 0.3), value: currentImageIndex)
                    
                    // Investment Strategy Icon - Top Left
                    VStack {
                        HStack {
                            LeafIcon(
                                iconName: model.investmentStrategy.iconName,
                                color: model.investmentStrategy.color,
                                imageOffset: CGPoint(x: -4, y: -2)
                            )

                            Spacer()
                        }
                        .padding(.top, 0)
                        .padding(.leading, 0)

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
                    // Property Title
                    Text(model.title)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(Color.black)
                        .multilineTextAlignment(.leading)
                        .lineLimit(2)
                        .padding(.top, 8)
                        .padding(.bottom, 12)
                        .padding(.horizontal, 12)

                    // Property Specifications with UAE Flag
                    HStack(spacing: 4) {
                        Text(model.specifications)
                            .font(.system(size: 14, weight: .regular))
                            .foregroundStyle(Color.darkGray)
                        
                        Rectangle()
                            .fill(Color.darkGray)
                            .frame(width: 1, height: 12)
                        
                        // UAE Flag Icon
                        Image.uaeFlag
                            .resizable()
                            .frame(width: 14, height: 14)

                        Text(model.location)
                            .font(.system(size: 14, weight: .regular))
                            .foregroundStyle(Color.darkGray)
                    }
                    .padding(.bottom, 16)
                    .padding(.horizontal, 12)
                    
                    // Separator Line
                    Rectangle()
                        .fill(Color.cardOutline.opacity(0.4))
                        .frame(height: 0.6)
                        .frame(maxWidth: .infinity)
                        .padding(.bottom, 12)

                    // Financial Metrics - Two Rows
                    VStack(alignment: .leading, spacing: 4) {
                        // Metric Labels Row
                        HStack(spacing: 4) {
                            Text("Net Rental Yield")
                                .font(.system(size: 10, weight: .regular))
                                .multilineTextAlignment(.leading)
                                .foregroundStyle(Color.darkGray)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            Text("Capital Appreciation")
                                .font(.system(size: 10, weight: .regular))
                                .multilineTextAlignment(.center)
                                .foregroundStyle(Color.darkGray)
                                .frame(maxWidth: .infinity, alignment: .center)

                            Text("5 Year Return")
                                .font(.system(size: 10, weight: .regular))
                                .multilineTextAlignment(.trailing)
                                .foregroundStyle(Color.black)
                                .frame(maxWidth: .infinity, alignment: .trailing)
                        }
                        
                        // Metric Values Row
                        HStack(spacing: 4) {
                            Text(model.netRentalYield)
                                .font(.system(size: 14, weight: .bold))
                                .multilineTextAlignment(.leading)
                                .foregroundStyle(Color.black)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            Text(model.capitalAppreciation)
                                .font(.system(size: 14, weight: .bold))
                                .multilineTextAlignment(.center)
                                .foregroundStyle(Color.black)
                                .frame(maxWidth: .infinity, alignment: .center)

                            Text(model.fiveYearReturn)
                                .font(.system(size: 14, weight: .bold))
                                .multilineTextAlignment(.trailing)
                                .foregroundStyle(Color.black)
                                .frame(maxWidth: .infinity, alignment: .trailing)
                        }
                    }
                    .padding(.bottom, 12)
                    .padding(.horizontal, 12)
                    
                    // Separator Line
                    Rectangle()
                        .fill(Color.cardOutline.opacity(0.4))
                        .frame(height: 0.6)
                        .frame(maxWidth: .infinity)
                        .padding(.bottom, 16)
                    
                    // Price and Funding Section
                    HStack(alignment: .center) {
                        Text(model.price, format: .currency(code: "AED"))
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(Color.black)

                        Spacer()

                        HStack(alignment: .center, spacing: 8) {
                            Text("\(Int(model.fundingPercentage))% \(model.fundingStatusText)")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(Color.darkGray)

                            // Funding Progress Bar
                            GeometryReader { geometry in
                                ZStack(alignment: .leading) {
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(Color.secondaryGreen4)
                                        .frame(height: 8)

                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(Color.filterGreen)
                                        .frame(
                                            width: geometry.size.width * CGFloat(model.fundingPercentage) / 100,
                                            height: 8
                                        )
                                        .animation(.easeInOut(duration: 0.6), value: model.fundingPercentage)
                                }
                            }
                            .frame(width: 60, height: 4)
                        }
                    }
                    .padding(.bottom, 16)
                    .padding(.horizontal, 12)
                    
                    // Separator Line
                    Rectangle()
                        .fill(Color.cardOutline.opacity(0.4))
                        .frame(height: 0.6)
                        .frame(maxWidth: .infinity)
                        .padding(.bottom, 8)

                    // Location Section
                    HStack(spacing: 4) {
                        Spacer()

                        Image.locationPin
                            .foregroundStyle(Color.primaryOrange)
                            .font(.system(size: 14))

                        Text(model.distanceFromBurjKhalifa)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Color.black)

                        Spacer()
                    }
                    .background(Color.cardFillMedium)
                    .padding(.horizontal, 12)
                }
                .padding(.bottom, 8)
            }
            .background(Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.cardOutline.opacity(0.4), lineWidth: 1)
            )
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }
}

