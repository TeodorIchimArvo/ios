//
//  EarnMoreSheet.swift
//  Arvo
//
//  Created by Konrad on 17.01.2026.
//

import SwiftUI
import Charts
import DesignSystem

struct DistributionItem: Identifiable {
    let id = UUID()
    let name: String
    let percentage: Double
    let value: Double
    let color: Color
}

struct EarnMoreSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTab: Int = 0

    // Mock data for Areas
    private let areasData: [DistributionItem] = [
        DistributionItem(name: "Downtown Dubai", percentage: 40, value: 473000, color: .primaryOrange),
        DistributionItem(name: "Dubai Marina", percentage: 30, value: 373500, color: .secondaryGreen2),
        DistributionItem(name: "Business Bay", percentage: 20, value: 249000, color: Color(red: 0.2, green: 0.4, blue: 0.5)),
        DistributionItem(name: "Palm Jumeirah", percentage: 10, value: 124000, color: Color.gray)
    ]

    // Mock data for Strategy
    private let strategyData: [DistributionItem] = [
        DistributionItem(name: "High Yield", percentage: 45, value: 473000, color: .primaryOrange),
        DistributionItem(name: "Value Growth", percentage: 35, value: 273000, color: .secondaryGreen2),
        DistributionItem(name: "Balanced", percentage: 20, value: 173000, color: Color(red: 0.2, green: 0.4, blue: 0.5))
    ]

    private var currentData: [DistributionItem] {
        selectedTab == 0 ? areasData : strategyData
    }

    var body: some View {
        VStack(spacing: 0) {
            // Close button
            HStack {
                Spacer()
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(.gray)
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 16)

            // Tab selector
            tabSelector
                .padding(.top, 16)

            // Donut chart
            donutChart
                .padding(.top, 24)
                .padding(.horizontal, 40)

            // Legend
            legendView
                .padding(.top, 24)
                .padding(.horizontal, 24)

            Spacer()
        }
        .presentationDetents([.height(550)])
        .presentationDragIndicator(.visible)
    }

    // MARK: - Tab Selector
    private var tabSelector: some View {
        HStack(spacing: 0) {
            tabButton(title: "Areas", index: 0)
            tabButton(title: "Strategy", index: 1)
        }
        .padding(.horizontal, 24)
    }

    private func tabButton(title: String, index: Int) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedTab = index
            }
        } label: {
            VStack(spacing: 8) {
                Text(title)
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundColor(selectedTab == index ? .black : .gray)

                Rectangle()
                    .fill(selectedTab == index ? Color.primaryOrange : Color.clear)
                    .frame(height: 2)
            }
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Donut Chart
    private var donutChart: some View {
        Chart(currentData) { item in
            SectorMark(
                angle: .value("Value", item.percentage),
                innerRadius: .ratio(0.6),
                outerRadius: .ratio(1.0)
            )
            .foregroundStyle(item.color)
        }
        .chartLegend(.hidden)
        .frame(height: 200)
    }

    // MARK: - Legend
    private var legendView: some View {
        VStack(spacing: 16) {
            ForEach(currentData) { item in
                HStack {
                    // Color indicator
                    Circle()
                        .fill(item.color)
                        .frame(width: 8, height: 8)

                    // Name
                    Text(item.name)
                        .font(.blinker(size: 16))
                        .foregroundColor(.black)

                    Spacer()

                    // Percentage
                    Text("\(Int(item.percentage))%")
                        .font(.blinker(size: 16))
                        .foregroundColor(.black)
                        .frame(width: 50, alignment: .trailing)

                    // Value
                    Text(formatCurrency(item.value))
                        .font(.blinkerSemiBold(size: 16))
                        .foregroundColor(.black)
                        .frame(width: 100, alignment: .trailing)
                }
            }
        }
        .padding(20)
        .background(Color.backgroundLightGray)
        .cornerRadius(12)
    }

    private func formatCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        let formatted = formatter.string(from: NSNumber(value: value)) ?? "\(Int(value))"
        return "Đ \(formatted)"
    }
}

#Preview {
    Color.gray.opacity(0.3)
        .ignoresSafeArea()
        .sheet(isPresented: .constant(true)) {
            EarnMoreSheet()
        }
}
