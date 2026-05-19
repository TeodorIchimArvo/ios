//
//  PropertiesView.swift
//  Arvo
//
//  Created by Farid Shabonov on 05.09.2025.
//

import DesignSystem
import SwiftUI

struct PropertiesView: View {
    @Binding var path: [PropertiesNavigation]
    @Binding var generalSelectedTab: AppTab
    @StateObject private var viewModel: PropertiesViewModel
    @StateObject private var mapViewModel = MapTilerViewModel()
    @StateObject private var onboardingManager = OnboardingManager.shared
    @State private var isBottomSheetExpanded: Bool = true // Expanded by default after login/signup
    @State private var showBottomSheet: Bool = false

    init(path: Binding<[PropertiesNavigation]>, generalSelectedTab: Binding<AppTab>) {
        self._path = path
        self._generalSelectedTab = generalSelectedTab
        self._viewModel = StateObject(wrappedValue: PropertiesViewModel())
    }

    var body: some View {
        NavigationStack(path: $path) {
            ZStack {
                // Background Map View
                mapBackgroundView

                // Bottom Sheet - shown with animation after content loads
                if showBottomSheet {
                ScrollableBottomSheet(
                    isExpanded: $isBottomSheetExpanded,
                        collapsedHeight: 138,
                        expandedHeight: 0.9,
                        includeTabBarHeight: true
                ) {
                    VStack(spacing: 0) {
                        // Filter Tabs
                        filterTabsView

                        // Investment Strategy Filter Chips
                        filterChipsView

                        // Properties List
                        propertiesListContent
                    }
                    .padding(.horizontal, 16)
                  }
                  .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .padding(.bottom, -16)
            .navigationDestination(for: PropertiesNavigation.self) { destination in
                switch destination {
                case .propertyDetails(let propertyCard):
                    PropertyDetailView(
                        propertyCard: propertyCard,
                        sharedMapView: mapViewModel.mapView,
                        generalSelectedTab: $generalSelectedTab,
                        onNavigateToProperty: { newProperty in
                            // Navigate to the new property's detail view
                            path.append(.propertyDetails(propertyCard: newProperty))
                        },
                        onNavigateToCart: {
                            path.append(.cart)
                        }
                    )
                case .cart:
                    CartView(
                        generalSelectedTab: $generalSelectedTab,
                        onPopToRoot: { path = [] }
                    )
                }
            }
            .onAppear {
                viewModel.loadProperties()
            }
            .onChange(of: viewModel.isLoading) { _, isLoading in
                if !isLoading && !viewModel.properties.isEmpty && !showBottomSheet {
                    // Animate bottom sheet in after content loads
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                        showBottomSheet = true
                    }
                }
            }
            .onChange(of: onboardingManager.onboardingCompleted) { oldValue, newValue in
                // Reload properties data when onboarding completes
                // Map will be synced via onChange(of: viewModel.properties)
                if newValue && !oldValue {
                    print("🔄 PropertiesView - Onboarding completed, reloading properties...")
                    viewModel.refreshProperties()
                }
            }
            .onChange(of: viewModel.selectedStatus) { _, _ in
                // Sync map with filtered properties when status filter changes
                mapViewModel.updateFilteredProperties(viewModel.filteredProperties)
            }
            .onChange(of: viewModel.selectedStrategy) { _, _ in
                // Sync map with filtered properties when strategy filter changes
                mapViewModel.updateFilteredProperties(viewModel.filteredProperties)
            }
            .onChange(of: viewModel.properties) { _, _ in
                // Sync map when properties are initially loaded
                mapViewModel.updateFilteredProperties(viewModel.filteredProperties)
            }
        }
    }

    // MARK: - Background Map View
    private var mapBackgroundView: some View {
        MapTilerView(path: $path, viewModel: mapViewModel)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .ignoresSafeArea(.all, edges: .top)
    }

    // MARK: - Filter Tabs View
    private var filterTabsView: some View {
        HStack(alignment: .center, spacing: 0) {
            ForEach(Array(PropertyStatus.allCases.enumerated()), id: \.element) { index, status in
                Button {
                    viewModel.selectedStatus = status
                } label: {
                    Text(status.rawValue)
                        .font(.system(size: 16, weight: .medium))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(
                            viewModel.selectedStatus == status
                                ? Color.primaryOrange : Color.darkGray
                        )
                        .frame(maxWidth: .infinity, alignment: .center)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                // Add separator between items (not after last)
                if index < PropertyStatus.allCases.count - 1 {
                    Rectangle()
                        .fill(Color.filterLightGray)
                        .frame(width: 1)
                }
            }
        }
        .frame(height: 44)
        .background(Color.white)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.filterLightGray, lineWidth: 1)
        )
        .cornerRadius(20)
        .padding(.bottom, 16)
    }

    // MARK: - Filter Chips View
    private var filterChipsView: some View {
        HStack(alignment: .center, spacing: 8) {
            ForEach(InvestmentStrategy.allCases, id: \.self) { strategy in
                FilterChip(
                    title: strategy.rawValue,
                    iconName: strategy.iconName,
                    isSelected: viewModel.selectedStrategy == strategy,
                    action: {
                        if viewModel.selectedStrategy == strategy {
                            viewModel.selectedStrategy = nil
                        } else {
                            viewModel.selectedStrategy = strategy
                        }
                    }
                )
            }
        }
        .padding(.bottom, 20)
    }

    // MARK: - Properties List Content
    private var propertiesListContent: some View {
        VStack(spacing: 16) {
            if viewModel.filteredProperties.isEmpty {
                // Empty state
                VStack(spacing: 16) {
                    Image.noProperities
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 120, height: 120)

                    Text("There are currently no \(viewModel.selectedStatus.rawValue) properties")
                        .font(.blinkerBold(size: 18))
                        .foregroundColor(.black)
                        .multilineTextAlignment(.center)

                    Text("Check in later or watch for notifications!")
                        .font(.blinker(size: 14))
                        .foregroundColor(.buttonDarkGray)
                        .multilineTextAlignment(.center)
                    Spacer()
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 80)
            } else {
                ForEach(viewModel.filteredProperties, id: \.id) { property in
                    PropertyCard(
                        model: property,
                        action: PropertyCardAction(
                            onCardTapped: {
                                viewModel.selectProperty(propertyId: property.id)
                                path.append(.propertyDetails(propertyCard: property))
                            },
                            onLikeTapped: {
                                viewModel.togglePropertyLike(propertyId: property.id)
                            }
                        )
                    )
                }
            }
        }
        .padding(.bottom, 80)
    }
}
