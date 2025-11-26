import Charts
import SwiftUI

public struct InvestmentData: Identifiable {
    public let id = UUID()
    public let year: Int
    public let invested: Double  // green part
    public let projected: Double  // total (green + gray)

    public init(year: Int, invested: Double, projected: Double) {
        self.year = year
        self.invested = invested
        self.projected = projected
    }
}

public struct InvestmentCalculatorChartView: View {
    @Environment(\.dismiss) private var dismiss

    // MARK: - Text Parameters
    let titleText: String
    let projectedReturnTitleText: String
    let projectedReturnText: String
    let projectedReturnSuffixText: String
    let closeButtonText: String
    let xAxisTitle: String
    let yAxisTitle: String
    let yAxisValueFormatter: (Double) -> String
    let investments: [InvestmentData]
    let onDismiss: (() -> Void)?

    public init(
        titleText: String,
        projectedReturnTitleText: String,
        projectedReturnText: String,
        projectedReturnSuffixText: String,
        closeButtonText: String,
        xAxisTitle: String,
        yAxisTitle: String,
        yAxisValueFormatter: @escaping (Double) -> String,
        investments: [InvestmentData],
        onDismiss: (() -> Void)? = nil
    ) {
        self.titleText = titleText
        self.projectedReturnTitleText = projectedReturnTitleText
        self.projectedReturnText = projectedReturnText
        self.projectedReturnSuffixText = projectedReturnSuffixText
        self.closeButtonText = closeButtonText
        self.xAxisTitle = xAxisTitle
        self.yAxisTitle = yAxisTitle
        self.yAxisValueFormatter = yAxisValueFormatter
        self.investments = investments
        self.onDismiss = onDismiss
    }

    public var body: some View {
        VStack(spacing: 20) {
            // Header
            HStack {
                Text(titleText)
                    .font(.headline)
                    .foregroundColor(.black)
                Spacer()
                Button {
                    onDismiss?() ?? dismiss()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(.gray)
                }
            }

            // Chart
            Chart {
                ForEach(investments) { item in
                    // green invested part
                    BarMark(
                        x: .value(xAxisTitle, String(item.year)),
                        yStart: .value(yAxisTitle, 0),
                        yEnd: .value(yAxisTitle, item.invested),
                        width: 20
                    )
                    .foregroundStyle(Color(.secondaryGreen2))
                    .cornerRadius(3)

                    // gray projected growth part
                    BarMark(
                        x: .value(xAxisTitle, String(item.year)),
                        yStart: .value(yAxisTitle, item.invested),
                        yEnd: .value(yAxisTitle, item.projected),
                        width: 20
                    )
                    .foregroundStyle(Color.gray.opacity(0.3))
                    .cornerRadius(3)
                }
            }
            .frame(height: 200)
            .chartYAxis {
                AxisMarks(position: .leading, values: .stride(by: 1000)) { value in
                    AxisGridLine()
                    AxisTick()
                    AxisValueLabel {
                        if let v = value.as(Double.self) {
                            Text(yAxisValueFormatter(v))
                                .font(.caption2)
                                .foregroundColor(Color(.sand5))
                        }
                    }
                }
            }
            .chartXAxis {
                AxisMarks(values: investments.map { String($0.year) }) { value in
                    AxisValueLabel {
                        if let v = value.as(String.self) {
                            Text(v)
                                .font(.caption)
                                .foregroundColor(Color(.sand5))
                        }
                    }
                }
            }

            // Summary text
            VStack(spacing: 4) {
                HStack {
                    Text(projectedReturnTitleText)
                        .font(.subheadline)
                        .foregroundColor(Color(.sand2))
                    Spacer()
                }
                HStack {
                    Group {
                        Text(projectedReturnText)
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(Color(.secondaryGreen2))
                            + Text(projectedReturnSuffixText)
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(Color(.sand2))
                    }
                    Spacer()
                }
            }
            .multilineTextAlignment(.center)

            // Close button styled like screenshot
            Button(action: {
                onDismiss?() ?? dismiss()
            }) {
                Text(closeButtonText)
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color(.mortar3), lineWidth: 1)
                    )
                    .cornerRadius(8)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.15), radius: 10, x: 0, y: 4)
        )
        .padding(.horizontal, 16)
    }
}

#Preview {
    ZStack {
        Color.gray.opacity(0.3).ignoresSafeArea()
        InvestmentCalculatorChartView(
            titleText: "Investment Calculator",
            projectedReturnTitleText: "Projected investment return of",
            projectedReturnText: "AED 78,325",
            projectedReturnSuffixText: " in 5 years",
            closeButtonText: "Close Chart",
            xAxisTitle: "Year",
            yAxisTitle: "Amount",
            yAxisValueFormatter: { v in "$\(Int(v / 1000))K" },
            investments: [
                InvestmentData(year: 2025, invested: 5500, projected: 8500),
                InvestmentData(year: 2026, invested: 5800, projected: 8800),
                InvestmentData(year: 2027, invested: 6200, projected: 9400),
                InvestmentData(year: 2028, invested: 6500, projected: 10000),
                InvestmentData(year: 2029, invested: 7000, projected: 10500),
            ]
        )
    }
}
