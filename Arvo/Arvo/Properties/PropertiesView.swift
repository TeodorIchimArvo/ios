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
    @StateObject private var cartManager = CartManager.shared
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
            .safeAreaInset(edge: .top) {
                HStack {
                    Spacer()
                    HStack(spacing: 12) {
                        CircledButton(type: .bell) { }
                        CircledButton(type: .cart, badgeCount: cartManager.itemCount) {
                            path.append(.cart)
                        }
                    }
                    .padding(.trailing, 16)
                }
                .padding(.top, 8)
                .padding(.bottom, 4)
                .background(Color.clear)
            }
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
            .onChange(of: viewModel.selectedStrategies) { _, _ in
                // Sync map with filtered properties when strategy filter changes
                mapViewModel.updateFilteredProperties(viewModel.filteredProperties)
            }
            .onChange(of: viewModel.properties) { _, _ in
                // Sync map when properties are initially loaded
                mapViewModel.updateFilteredProperties(viewModel.filteredProperties)
                // Surface the bottom sheet if properties arrive after the
                // isLoading transition already fired (e.g., the backend-core
                // side-fetch appends results after the primary fetch finished).
                if !viewModel.isLoading && !viewModel.properties.isEmpty && !showBottomSheet {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                        showBottomSheet = true
                    }
                }
            }
        }
    }

    // MARK: - Background Map View
    private var mapBackgroundView: some View {
        MapTilerView(path: $path, viewModel: mapViewModel)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .ignoresSafeArea(.all, edges: .top)
    }

    private let primaryTabs: [PropertyStatus] = [.upcoming, .available, .funded]

    // MARK: - Filter Tabs View
    private var filterTabsView: some View {
        HStack(alignment: .center, spacing: 0) {
            ForEach(Array(primaryTabs.enumerated()), id: \.element) { index, status in
                Button {
                    viewModel.selectedStatus = status
                } label: {
                    Text(status.rawValue)
                        .font(.blinkerSemiBold(size: 16))
                        .foregroundStyle(
                            viewModel.selectedStatus == status
                                ? Color.primaryOrange : Color.sand5
                        )
                        .frame(maxWidth: .infinity)
                        .frame(height: 36)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                if index < primaryTabs.count - 1 {
                    Rectangle()
                        .fill(Color.sand8)
                        .frame(width: 1, height: 20)
                }
            }
        }
        .frame(height: 36)
        .background(Color.cardFillMedium)
        .cornerRadius(18)
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.sand8, lineWidth: 1))
        .padding(.horizontal, 12)
        .padding(.bottom, 16)
    }

    // MARK: - Filter Chips View
    private var filterChipsView: some View {
        HStack(alignment: .center, spacing: 8) {
            ForEach(InvestmentStrategy.allCases, id: \.self) { strategy in
                FilterChip(
                    title: strategy.rawValue,
                    iconName: strategy.iconName,
                    isSelected: viewModel.selectedStrategies.contains(strategy),
                    isDisabled: !(viewModel.strategyAvailability[strategy] ?? true),
                    color: strategy.color,
                    action: {
                        if viewModel.selectedStrategies.contains(strategy) {
                            viewModel.selectedStrategies.remove(strategy)
                        } else {
                            viewModel.selectedStrategies.insert(strategy)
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
