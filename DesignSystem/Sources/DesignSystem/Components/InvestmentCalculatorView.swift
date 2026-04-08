import SwiftUI

public struct InvestmentCalculatorView: View {
    @FocusState private var isInvestmentFieldFocused: Bool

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

    // MARK: - Slider Configuration
    let holdingPeriodMin: Double
    let holdingPeriodMax: Double
    let holdingPeriodStep: Double

    // MARK: - Callbacks
    let onInvestmentChanged: ((Double) -> Void)?
    let onHoldingPeriodChanged: ((Double) -> Void)?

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
        holdingPeriodMin: Double = 1,
        holdingPeriodMax: Double = 5,
        holdingPeriodStep: Double = 1,
        onInvestmentChanged: ((Double) -> Void)? = nil,
        onHoldingPeriodChanged: ((Double) -> Void)? = nil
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
        self.holdingPeriodMin = holdingPeriodMin
        self.holdingPeriodMax = holdingPeriodMax
        self.holdingPeriodStep = holdingPeriodStep
        self.onInvestmentChanged = onInvestmentChanged
        self.onHoldingPeriodChanged = onHoldingPeriodChanged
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
                    resultsCard
                    totalReturnCard
                }

                disclaimerCard
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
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
    }

    // MARK: - Drag Handle

    private var dragHandle: some View {
        RoundedRectangle(cornerRadius: 6)
            .fill(Color.mortar2)
            .frame(width: 64, height: 4)
            .frame(maxWidth: .infinity)
            .padding(.top, 6)
            .padding(.bottom, 12)
    }

    // MARK: - Header

    private var headerSection: some View {
        HStack {
            Text(titleText)
                .font(.blinkerSemiBold(size: 24))
                .foregroundStyle(Color.textVeryDarkGray)
            Spacer()
        }
        .padding(16)
    }

    // MARK: - Initial Investment

    private var initialInvestmentSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(initialInvestmentTitleText)
                .font(.blinker(size: 14))
                .foregroundStyle(Color.textVeryDarkGray)

            HStack(spacing: 2) {
                Image.dirhamSign
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 18, height: 18)

                TextField(
                    "",
                    text: Binding(
                        get: {
                            if isInvestmentFieldFocused {
                                return String(format: "%.0f", initialInvestmentValue)
                            }
                            let formatter = NumberFormatter()
                            formatter.numberStyle = .decimal
                            formatter.maximumFractionDigits = 0
                            return formatter.string(from: NSNumber(value: initialInvestmentValue)) ?? ""
                        },
                        set: { newValue in
                            let numericString = newValue.filter { "0123456789".contains($0) }
                            if numericString.isEmpty {
                                initialInvestmentValue = 0
                            } else if let value = Double(numericString) {
                                initialInvestmentValue = max(0, min(value, 100_000_000))
                            }
                            onInvestmentChanged?(initialInvestmentValue)
                        }
                    )
                )
                .keyboardType(.numberPad)
                .focused($isInvestmentFieldFocused)
                .font(.blinkerSemiBold(size: 16))
                .foregroundStyle(Color.textVeryDarkGray)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 10)
            .frame(height: 44)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.cardOutlineBright, lineWidth: 1)
            )
        }
    }

    // MARK: - Helpers

    private func dismissKeyboard() {
        isInvestmentFieldFocused = false
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil, from: nil, for: nil
        )
    }

    // MARK: - Holding Period

    private var holdingPeriodSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(holdingPeriodTitleText)
                    .font(.blinker(size: 14))
                    .foregroundStyle(Color.textVeryDarkGray)
                Spacer()
                Text("\(Int(holdingPeriodValue)) \(holdingPeriodSuffix)")
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundStyle(Color.textVeryDarkGray)
            }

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
                    .font(.blinker(size: 14))
                    .foregroundStyle(Color.textDarkBrownGray)
                Spacer()
                Text(holdingPeriodMaxLabel)
                    .font(.blinker(size: 14))
                    .foregroundStyle(Color.textDarkBrownGray)
            }
        }
    }

    // MARK: - Results Card

    private var resultsCard: some View {
        VStack(spacing: 4) {
            resultRow(title: rentalReturnTitleText, value: rentalReturnValueText)
            resultRow(title: valueGrowthTitleText, value: valueGrowthValueText)
        }
        .padding(12)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.cardOutlineBright, lineWidth: 1)
        )
    }

    private func resultRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(.blinker(size: 14))
                .foregroundStyle(Color.textDarkBrownGray)
            Spacer()
            HStack(spacing: 2) {
                Image.dirhamSign
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 16, height: 16)
                Text(value)
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundStyle(Color.textDarkBrownGray)
            }
        }
    }

    // MARK: - Total Return Card

    private var totalReturnCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(totalReturnTitleText)
                .font(.blinkerSemiBold(size: 18))
                .foregroundStyle(Color.textVeryDarkGray)

            HStack(spacing: 2) {
                Image.dirhamSign
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 24, height: 24)
                Text(totalReturnValueText)
                    .font(.blinkerSemiBold(size: 24))
                    .foregroundStyle(Color.secondaryGreen2)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.cardOutlineBright, lineWidth: 1)
        )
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
            .background(Color.cardBackgroundLight)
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

    var body: some View {
        InvestmentCalculatorView(
            titleText: "Calculator",
            initialInvestmentTitleText: "Initial Investment",
            holdingPeriodTitleText: "Holding Period",
            holdingPeriodMinLabel: "1 year",
            holdingPeriodMaxLabel: "5 years",
            holdingPeriodSuffix: "years",
            rentalReturnTitleText: "Rental Return",
            rentalReturnValueText: "1,821.00",
            valueGrowthTitleText: "Value Growth",
            valueGrowthValueText: "1,650.00",
            totalReturnTitleText: "Total Return on Investment",
            totalReturnValueText: "3,441.00",
            disclaimerText: "Above figures are approximates and not guaranteed",
            initialInvestmentValue: $investment,
            holdingPeriodValue: $holdingPeriod
        )
    }
}

#Preview {
    ZStack {
        Color.gray.opacity(0.3).ignoresSafeArea()
        InvestmentCalculatorPreviewHost()
    }
}
