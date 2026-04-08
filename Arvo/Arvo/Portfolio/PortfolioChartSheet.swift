//
//  PortfolioChartSheet.swift
//  Arvo
//
//  Created by Konrad on 11.11.2025.
//
//  Deprecated: Chart functionality has been removed from the calculator.
//  This file is kept for reference and will be removed in a future cleanup.
//

import SwiftUI
import DesignSystem

struct PortfolioChartSheet: View {
    @ObservedObject var viewModel: PortfolioViewModel

    var body: some View {
        Text("Chart view has been deprecated")
            .presentationDetents([.height(550)])
            .presentationDragIndicator(.visible)
    }
}
