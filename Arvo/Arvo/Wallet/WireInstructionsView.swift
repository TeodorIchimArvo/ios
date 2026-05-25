//
//  WireInstructionsView.swift
//  Arvo
//
//  Step inside `DepositSheet` shown after the backend returns a wire-deposit
//  payload. Displays the bank coordinates the user needs to make the
//  transfer; each row has a trailing copy button. Layout + colours mirror
//  the figma "Wire details" node (file eml4D4L6Htody8ALzTrDkL, 624:309398).
//

import DesignSystem
import CommonDomain
import PaymentsDomain
import SwiftUI
import UIKit

struct WireInstructionsView: View {
    let instructions: WireInstructions
    /// Closes the whole deposit sheet. The wire step has no "back" — the
    /// user already submitted the deposit; the only forward action is to
    /// dismiss after they've copied what they need.
    let onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            title
            rows
            if hasReference {
                referenceInfoBanner
            }
            
            PrimaryButton(
                title: "Close",
                style: .secondary,
                state: .normal,
                widthMode: .fullWidth,
                action: onClose
            )
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 24)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Title

    /// Matches the figma drawer header: 24pt Blinker SemiBold, `text/strong-950`.
    private var title: some View {
        Text("Wire Transfer Details")
            .font(.blinkerSemiBold(size: 24))
            .foregroundColor(.sand2)
            .padding(.bottom, 4)
    }

    // MARK: - Rows

    private var rows: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let reference = instructions.reference, !reference.isEmpty {
                row(title: "Reference Code", value: reference)
            }
            row(title: "Beneficiary", value: instructions.beneficiaryName)
            row(title: "Bank Name", value: instructions.bankName)
            row(title: "IBAN", value: instructions.iban)
            if let swiftBic = instructions.swiftBic, !swiftBic.isEmpty {
                row(title: "SWIFT Code", value: swiftBic)
            }
        }
    }

    /// Figma `New Listing` frame: row, justify-between, items-start, py-4.
    /// Label `text/sub-600` Blinker Regular 14/16; value group has 6pt gap
    /// between value text (`text/strong-950` Blinker SemiBold 14/16, trailing)
    /// and a 20×20 copy icon (`Icon/soft-400` = `Color.cardOutline`).
    private func row(title: String, value: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(title)
                .font(.blinker(size: 14))
                .foregroundColor(.textDarkBrownGray)
                .lineSpacing(0)
            Spacer(minLength: 8)
            HStack(alignment: .top, spacing: 6) {
                Text(value)
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundColor(.textVeryDarkGray)
                    .multilineTextAlignment(.trailing)
                    .lineSpacing(0)
                copyButton(value: value)
            }
        }
        .padding(.vertical, 4)
    }

    private func copyButton(value: String) -> some View {
        Button {
            UIPasteboard.general.string = value
        } label: {
            Image(systemName: "doc.on.doc")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 20, height: 20)
                .foregroundColor(.cardOutline)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Reference info banner

    private var hasReference: Bool {
        guard let reference = instructions.reference else { return false }
        return !reference.isEmpty
    }

    /// Mirrors the figma Alert & Notification component: row, items-start,
    /// gap 6, padding 8, radius 8, `state/information/lighter` background,
    /// `text/strong-950` (#171717) text. Icon is 16×16.
    private var referenceInfoBanner: some View {
        HStack(alignment: .top, spacing: 6) {
            Image(systemName: "info.circle.fill")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 16, height: 16)
                .foregroundColor(.alertInformationIcon)
            Text("Include the reference code in your transfer so we can match the payment to your deposit. Transfers may take 1–5 business days to arrive.")
                .font(.blinker(size: 12))
                .foregroundColor(.alertInformationText)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(8)
        .background(Color.alertInformationBackground)
        .cornerRadius(8)
    }
}

// MARK: - Previews

#Preview("Default (no SWIFT, no reference)") {
    // The backend currently omits `swiftBic` for most banks, so this is the
    // common case in production today.
    WireInstructionsView(
        instructions: WireInstructions(
            bankName: "Emirates NBD",
            swiftBic: nil,
            beneficiaryName: "Arvo Limited",
            iban: "AE00ARVO758899502707941",
            reference: nil,
            amount: Amount(minorUnits: 100_000, currency: "AED")
        ),
        onClose: {}
    )
    .background(Color.uiBackground)
}

#Preview("With Reference + SWIFT") {
    WireInstructionsView(
        instructions: WireInstructions(
            bankName: "Emirates NBD",
            swiftBic: "EBILAEAD",
            beneficiaryName: "Arvo Limited",
            iban: "AE00ARVO758899502707941",
            reference: "STKWIRE31816",
            amount: Amount(minorUnits: 250_000, currency: "AED")
        ),
        onClose: {}
    )
    .background(Color.uiBackground)
}
