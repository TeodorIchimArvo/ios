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
    @StateObject private var verificationBannerManager = VerificationBannerManager.shared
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

                // Verification Banner (appears above bottom sheet)
                VStack {
                    Spacer()

                    VerificationBannerView(
                        isVisible: $verificationBannerManager.shouldShowBanner,
                        onGetVerifiedTapped: {
                            verificationBannerManager.startVerification()
                        }
                    )
                }
                .ignoresSafeArea(.keyboard)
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
                    CartView()
                }
            }
            .onAppear {
                viewModel.loadProperties()
                // Check verification status when view appears
                Task {
                    await verificationBannerManager.checkVerificationStatus()
                }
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
                if newValue && !oldValue {
                    print("🔄 PropertiesView - Onboarding completed, reloading properties...")
                    viewModel.refreshProperties()
                    mapViewModel.loadProperties()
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

    // MARK: - Filter Tabs View
    private var filterTabsView: some View {
        ZStack {
            // Main content with buttons
            HStack(alignment: .center, spacing: 0) {
                ForEach(PropertyStatus.allCases, id: \.self) { status in
                    Button(action: {
                        viewModel.selectedStatus = status
                    }) {
                        Text(status.rawValue)
                            .font(.system(size: 16, weight: .medium))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(
                                viewModel.selectedStatus == status
                                    ? Color.primaryOrange : Color.darkGray
                            )
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.vertical, 12)
                    }
                    .buttonStyle(.plain)
                }
            }
            .background(Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.filterLightGray, lineWidth: 1)
            )
            .cornerRadius(20)

            // Overlay separators positioned exactly between buttons
            GeometryReader { geometry in
                let buttonWidth = geometry.size.width / CGFloat(PropertyStatus.allCases.count)

                HStack(spacing: 0) {
                    ForEach(Array(PropertyStatus.allCases.enumerated()), id: \.element) {
                        index, status in
                        if index < PropertyStatus.allCases.count - 1 {
                            Spacer()
                                .frame(width: buttonWidth)

                            Rectangle()
                                .fill(Color.filterLightGray)
                                .frame(width: 1)
                                .frame(height: geometry.size.height)
                        }
                    }
                }
            }
        }
        .padding(.bottom, 16)
    }

    // MARK: - Filter Chips View
    private var filterChipsView: some View {
        HStack(alignment: .center, spacing: 8) {
            ForEach(InvestmentStrategy.allCases, id: \.self) { strategy in
                PrimaryButton(
                    title: strategy.rawValue,
                    style: .secondary,
                    state: viewModel.selectedStrategy == strategy ? .pressed : .normal,
                    iconName: strategy.iconName,
                    fontSize: 12,
                    borderMode: .rounded,
                    action: {
                        viewModel.selectedStrategy = strategy
                    }
                )
                .frame(minWidth: 0, maxWidth: .infinity)
                .fixedSize(horizontal: true, vertical: false)
            }
        }
        .padding(.bottom, 20)
    }

    // MARK: - Properties List Content
    private var propertiesListContent: some View {
        VStack(spacing: 16) {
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
        .padding(.bottom, 80)
    }
}
