import SwiftUI

public struct InvestmentCalculatorView: View {
    enum FocusedField: Hashable {
        case investment
        case netRentalReturn
        case valueGrowth
    }

    @FocusState private var focusedField: FocusedField?

    @State private var netRentalReturnPercentText: String = ""
    @State private var valueGrowthPercentText: String = ""

    // MARK: - Text Parameters
    let titleText: String
    let initialInvestmentTitleText: String
    let holdingPeriodTitleText: String
    let holdingPeriodMinLabel: String
    let holdingPeriodMaxLabel: String
    let holdingPeriodSuffix: String
    let rentalReturnTitleText: String
    let rentalReturnValueText: String
    let valueGrowthTitleText: String
    let valueGrowthValueText: String
    let totalReturnTitleText: String
    let totalReturnValueText: String
    let disclaimerText: String

    // MARK: - Bindings
    @Binding var initialInvestmentValue: Double
    @Binding var holdingPeriodValue: Double
    @Binding var netRentalReturnPercent: Double
    @Binding var valueGrowthPercent: Double

    // MARK: - Slider Configuration
    let holdingPeriodMin: Double
    let holdingPeriodMax: Double
    let holdingPeriodStep: Double

    // MARK: - Callbacks
    let onInvestmentChanged: ((Double) -> Void)?
    let onHoldingPeriodChanged: ((Double) -> Void)?
    let onNetRentalReturnChanged: ((Double) -> Void)?
    let onValueGrowthChanged: ((Double) -> Void)?

    public init(
        titleText: String,
        initialInvestmentTitleText: String,
        holdingPeriodTitleText: String,
        holdingPeriodMinLabel: String,
        holdingPeriodMaxLabel: String,
        holdingPeriodSuffix: String,
        rentalReturnTitleText: String,
        rentalReturnValueText: String,
        valueGrowthTitleText: String,
        valueGrowthValueText: String,
        totalReturnTitleText: String,
        totalReturnValueText: String,
        disclaimerText: String,
        initialInvestmentValue: Binding<Double>,
        holdingPeriodValue: Binding<Double>,
        netRentalReturnPercent: Binding<Double>,
        valueGrowthPercent: Binding<Double>,
        holdingPeriodMin: Double = 1,
        holdingPeriodMax: Double = 5,
        holdingPeriodStep: Double = 1,
        onInvestmentChanged: ((Double) -> Void)? = nil,
        onHoldingPeriodChanged: ((Double) -> Void)? = nil,
        onNetRentalReturnChanged: ((Double) -> Void)? = nil,
        onValueGrowthChanged: ((Double) -> Void)? = nil
    ) {
        self.titleText = titleText
        self.initialInvestmentTitleText = initialInvestmentTitleText
        self.holdingPeriodTitleText = holdingPeriodTitleText
        self.holdingPeriodMinLabel = holdingPeriodMinLabel
        self.holdingPeriodMaxLabel = holdingPeriodMaxLabel
        self.holdingPeriodSuffix = holdingPeriodSuffix
        self.rentalReturnTitleText = rentalReturnTitleText
        self.rentalReturnValueText = rentalReturnValueText
        self.valueGrowthTitleText = valueGrowthTitleText
        self.valueGrowthValueText = valueGrowthValueText
        self.totalReturnTitleText = totalReturnTitleText
        self.totalReturnValueText = totalReturnValueText
        self.disclaimerText = disclaimerText
        self._initialInvestmentValue = initialInvestmentValue
        self._holdingPeriodValue = holdingPeriodValue
        self._netRentalReturnPercent = netRentalReturnPercent
        self._valueGrowthPercent = valueGrowthPercent
        self.holdingPeriodMin = holdingPeriodMin
        self.holdingPeriodMax = holdingPeriodMax
        self.holdingPeriodStep = holdingPeriodStep
        self.onInvestmentChanged = onInvestmentChanged
        self.onHoldingPeriodChanged = onHoldingPeriodChanged
        self.onNetRentalReturnChanged = onNetRentalReturnChanged
        self.onValueGrowthChanged = onValueGrowthChanged
        self._netRentalReturnPercentText = State(
            initialValue: Self.formatPercent(netRentalReturnPercent.wrappedValue)
        )
        self._valueGrowthPercentText = State(
            initialValue: Self.formatPercent(valueGrowthPercent.wrappedValue)
        )
    }

    public var body: some View {
        VStack(spacing: 0) {
            dragHandle

            headerSection

            VStack(spacing: 8) {
                VStack(spacing: 12) {
                    initialInvestmentSection
                    holdingPeriodSection
                }

                VStack(spacing: 12) {
                    resultsRow
                    totalReturnCard
                }

                disclaimerCard
            }
            .padding(.vertical, 12)
            
            Spacer()
        }
        .padding(.horizontal, 16)
        .background(Color.uiBackground)
        .clipShape(
            UnevenRoundedRectangle(
                topLeadingRadius: 30,
                topTrailingRadius: 30
            )
        )
        .onChange(of: holdingPeriodValue) {
            dismissKeyboard()
        }
        .onChange(of: netRentalReturnPercentText) { _, newValue in
            syncPercentText(
                newValue,
                text: $netRentalReturnPercentText,
                value: $netRentalReturnPercent,
                onChanged: onNetRentalReturnChanged
            )
        }
        .onChange(of: valueGrowthPercentText) { _, newValue in
            syncPercentText(
                newValue,
                text: $valueGrowthPercentText,
                value: $valueGrowthPercent,
                onChanged: onValueGrowthChanged
            )
        }
        .onChange(of: netRentalReturnPercent) { _, newValue in
            formatPercentTextIfBlurred(newValue,
                                       text: $netRentalReturnPercentText,
                                       fieldKey: .netRentalReturn)
        }
        .onChange(of: valueGrowthPercent) { _, newValue in
            formatPercentTextIfBlurred(newValue,
                                       text: $valueGrowthPercentText,
                                       fieldKey: .valueGrowth)
        }
        .onChange(of: focusedField) { _, _ in
            formatPercentTextIfBlurred(netRentalReturnPercent,
                                       text: $netRentalReturnPercentText,
                                       fieldKey: .netRentalReturn)
            formatPercentTextIfBlurred(valueGrowthPercent,
                                       text: $valueGrowthPercentText,
                                       fieldKey: .valueGrowth)
        }
    }

    // MARK: - Percent Formatting Helpers

    static func formatPercent(_ value: Double) -> String {
        if value.truncatingRemainder(dividingBy: 1) == 0 {
            return String(Int(value))
        }
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 2
        formatter.decimalSeparator = "."
        formatter.usesGroupingSeparator = false
        return formatter.string(from: NSNumber(value: value)) ?? String(value)
    }

    static func sanitizePercentInput(_ input: String) -> String {
        var sawDot = false
        var result = ""
        for character in input {
            if character.isNumber {
                result.append(character)
                continue
            }
            if (character == "." || character == ",") && !sawDot {
                result.append(".")
                sawDot = true
            }
        }
        return String(result.prefix(6))
    }

    static func parsePercent(_ input: String) -> Double {
        if input.isEmpty || input == "." {
            return 0
        }
        guard let value = Double(input) else { return 0 }
        return max(0, min(value, 100))
    }

    @ViewBuilder
    private func dirhamIcon(size: CGFloat, tint: Color? = nil) -> some View {
        if let tint {
            Image.dirhamSign
                .renderingMode(.template)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: size, height: size)
                .foregroundStyle(tint)
        } else {
            Image.dirhamSign
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: size, height: size)
        }
    }

    private func formatPercentTextIfBlurred(
        _ value: Double,
        text: Binding<String>,
        fieldKey: FocusedField
    ) {
        if focusedField != fieldKey {
            text.wrappedValue = Self.formatPercent(value)
        }
    }

    private func syncPercentText(
        _ newValue: String,
        text: Binding<String>,
        value: Binding<Double>,
        onChanged: ((Double) -> Void)?
    ) {
        let cleaned = Self.sanitizePercentInput(newValue)
        if cleaned != newValue {
            text.wrappedValue = cleaned
            return
        }
        let parsed = Self.parsePercent(cleaned)
        if value.wrappedValue != parsed {
            value.wrappedValue = parsed
            onChanged?(parsed)
        }
    }

    // MARK: - Drag Handle

    private var dragHandle: some View {
        RoundedRectangle(cornerRadius: 6)
            .fill(Color.mortar2)
            .frame(width: 64, height: 4)
            .frame(maxWidth: .infinity)
            .padding(.top, 6)
            .padding(.bottom, 16)
    }

    // MARK: - Header

    private var headerSection: some View {
        Text(titleText)
            .font(.blinkerSemiBold(size: 24))
            .foregroundStyle(Color.textVeryDarkGray)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, 6)
    }

    // MARK: - Initial Investment

    private var initialInvestmentSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(initialInvestmentTitleText)
                .font(.blinker(size: 14))
                .foregroundStyle(Color.textVeryDarkGray)

            HStack(spacing: 2) {
                dirhamIcon(size: 18)

                TextField(
                    "",
                    text: Binding(
                        get: {
                            if focusedField == .investment {
                                return String(format: "%.0f", initialInvestmentValue)
                            }
                            return initialInvestmentValue.formatted(.number.precision(.fractionLength(0)))
                        },
                        set: { newValue in
                            let numericString = newValue.filter { "0123456789".contains($0) }
                            initialInvestmentValue = max(0, min(Double(numericString) ?? 0, 100_000_000))
                            onInvestmentChanged?(initialInvestmentValue)
                        }
                    )
                )
                .keyboardType(.numberPad)
                .focused($focusedField, equals: .investment)
                .font(.blinkerSemiBold(size: 16))
                .foregroundStyle(Color.textVeryDarkGray)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 10)
            .frame(height: 44)
            .outlinedCard()
        }
    }

    // MARK: - Helpers

    private func dismissKeyboard() {
        focusedField = nil
    }

    // MARK: - Holding Period

    private var holdingPeriodSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(holdingPeriodTitleText)
                    .font(.blinker(size: 14))
                Spacer()
                Text("\(Int(holdingPeriodValue)) \(holdingPeriodSuffix)")
                    .font(.blinkerSemiBold(size: 16))
            }
            .foregroundStyle(Color.textVeryDarkGray)

            Slider(
                value: $holdingPeriodValue,
                minValue: holdingPeriodMin,
                maxValue: holdingPeriodMax,
                step: holdingPeriodStep,
                style: .primary,
                onValueChanged: onHoldingPeriodChanged
            )

            HStack {
                Text(holdingPeriodMinLabel)
                Spacer()
                Text(holdingPeriodMaxLabel)
            }
            .font(.blinker(size: 14))
            .foregroundStyle(Color.textDarkBrownGray)
        }
    }

    // MARK: - Results Row

    private var resultsRow: some View {
        HStack(alignment: .top, spacing: 12) {
            percentEstimateCard(
                title: rentalReturnTitleText,
                percentText: $netRentalReturnPercentText,
                fieldKey: .netRentalReturn,
                estimateText: rentalReturnValueText
            )
            percentEstimateCard(
                title: valueGrowthTitleText,
                percentText: $valueGrowthPercentText,
                fieldKey: .valueGrowth,
                estimateText: valueGrowthValueText
            )
        }
    }

    private func percentEstimateCard(
        title: String,
        percentText: Binding<String>,
        fieldKey: FocusedField,
        estimateText: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.blinker(size: 14))
                .foregroundStyle(Color.textVeryDarkGray)

            HStack(spacing: 2) {
                HStack(spacing: 0) {
                    TextField("0", text: percentText)
                        .keyboardType(.decimalPad)
                        .focused($focusedField, equals: fieldKey)
                        .font(.blinkerSemiBold(size: 16))
                        .foregroundStyle(Color.textVeryDarkGray)
                        .fixedSize()
                    Text("%")
                        .font(.blinkerSemiBold(size: 16))
                        .foregroundStyle(Color.textVeryDarkGray)
                }

                Spacer()

                HStack(spacing: 2) {
                    Text("≈")
                    dirhamIcon(size: 16, tint: Color.outline1)
                    Text(estimateText)
                }
                .font(.blinkerSemiBold(size: 16))
                .foregroundStyle(Color.outline1)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .outlinedCard()
            .contentShape(Rectangle())
            .onTapGesture {
                focusedField = fieldKey
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Total Return Card

    private var totalReturnCard: some View {
        HStack(spacing: 6) {
            Text(totalReturnTitleText)
                .font(.blinkerSemiBold(size: 18))
                .foregroundStyle(Color.textVeryDarkGray)

            Spacer()

            HStack(spacing: 2) {
                dirhamIcon(size: 24, tint: Color.primaryGreen)
                Text(totalReturnValueText)
                    .font(.blinkerSemiBold(size: 24))
                    .foregroundStyle(Color.primaryGreen)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(12)
        .outlinedCard()
    }

    // MARK: - Disclaimer

    private var disclaimerCard: some View {
        Text(disclaimerText)
            .font(.blinker(size: 12))
            .lineSpacing(4)
            .foregroundStyle(Color.textVeryDarkGray)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(12)
            .outlinedCard(background: Color.cardBackgroundLight)
    }
}

private extension View {
    func outlinedCard(background: Color = .white) -> some View {
        self
            .background(background)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.cardOutlineBright, lineWidth: 1)
            )
    }
}

// MARK: - Preview

struct InvestmentCalculatorPreviewHost: View {
    @State private var investment: Double = 10000
    @State private var holdingPeriod: Double = 3
    @State private var netRentalReturn: Double = 5
    @State private var valueGrowth: Double = 7.5

    var body: some View {
        InvestmentCalculatorView(
            titleText: "Calculator",
            initialInvestmentTitleText: "Initial Investment",
            holdingPeriodTitleText: "Holding Period",
            holdingPeriodMinLabel: "1 year",
            holdingPeriodMaxLabel: "5 years",
            holdingPeriodSuffix: "years",
            rentalReturnTitleText: "Net Rental Return (%)",
            rentalReturnValueText: "1,615.31",
            valueGrowthTitleText: "Value Growth (%)",
            valueGrowthValueText: "2,422.97",
            totalReturnTitleText: "Total Return",
            totalReturnValueText: "4,038.28",
            disclaimerText: "Above figures are approximates and not guaranteed",
            initialInvestmentValue: $investment,
            holdingPeriodValue: $holdingPeriod,
            netRentalReturnPercent: $netRentalReturn,
            valueGrowthPercent: $valueGrowth
        )
    }
}

#Preview {
    ZStack {
        Color.gray.opacity(0.3).ignoresSafeArea()
        InvestmentCalculatorPreviewHost()
    }
}
