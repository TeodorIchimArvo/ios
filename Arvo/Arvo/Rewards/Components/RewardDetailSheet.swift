//
//  RewardDetailSheet.swift
//  Arvo
//
//  Bottom-sheet content for a single rewards-activity detail. Receives a
//  fully pre-computed `RewardDetailViewItem`; all branching logic lives in
//  the projection, not here.
//
//  Layout (Figma "Drawer"):
//    • Title header — padding 16, blinkerSemiBold 24, textVeryDarkGray.
//    • Content — padding 16, vertical spacing 12 between:
//        1. Amount box
//        2. Related-property section (refunded only)
//        3. Rows block (no Dividers, spacing 12)
//        4. Footer note (if present)
//

import DesignSystem
import SwiftUI

// MARK: - Sheet

/// Renders the Reward Detail bottom-sheet content for an activity row.
/// Presentation binding and tap wiring are handled by the parent.
struct RewardDetailSheet: View {

    // MARK: - Properties

    let item: RewardDetailViewItem

    // MARK: - Body

    var body: some View {
        // Plain VStack (NOT a ScrollView): the sheet is presented via
        // `resizableSheet`, which sizes itself to the content's intrinsic
        // height. A ScrollView has no intrinsic height — it would report the
        // full screen and make the sheet fill the whole screen.
        VStack(alignment: .leading, spacing: 0) {
            titleHeader
            contentStack
        }
    }

    // MARK: - Header

    private var titleHeader: some View {
        Text(item.title)
            .font(.blinkerSemiBold(size: 24))
            .foregroundColor(Color.textVeryDarkGray)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
    }

    // MARK: - Content

    private var contentStack: some View {
        VStack(alignment: .leading, spacing: 12) {
            amountBox
            if let property = item.relatedProperty {
                relatedPropertySection(property)
            }
            detailRows
            if let note = item.footerNote {
                footerNoteBox(note)
            }
        }
        .padding(16)
    }

    // MARK: - Amount Box

    /// Highlighted amount box — `#F7F7F7` background, `#EBEBEB` border,
    /// "Amount" label left and CurrencyText right.
    private var amountBox: some View {
        HStack(spacing: 8) {
            Text(NSLocalizedString("rewards.detail.amount", comment: ""))
                .font(.blinkerSemiBold(size: 16))
                .foregroundColor(Color.textDarkBrownGray)
            Spacer(minLength: 8)
            CurrencyText.semiBold(
                value: item.amountValue,
                size: 20,
                color: Color.textVeryDarkGray
            )
        }
        .padding(12)
        .background(Color.bgSurface800)
        .cornerRadius(12)
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.strokeSoft100, lineWidth: 1)
        }
    }

    // MARK: - Related Property

    /// "Related Property" section: header label + white card with `PropertyThumbnailRow`.
    private func relatedPropertySection(
        _ property: RewardDetailViewItem.RelatedPropertyDisplay
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(NSLocalizedString("rewards.detail.relatedProperty", comment: ""))
                .font(.blinkerSemiBold(size: 14))
                .foregroundColor(Color.textSoft300)
                .padding(.vertical, 4)
            PropertyThumbnailRow(
                imageURL: nil,
                name: property.name,
                bedsText: property.bedsText,
                areaText: property.areaText
            )
            .padding(12)
            .background(Color.white)
            .cornerRadius(16)
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.strokeSoft100, lineWidth: 1)
            }
        }
    }

    // MARK: - Detail Rows

    /// Vertical stack of label/value rows — NO `Divider()`, spacing 12.
    private var detailRows: some View {
        VStack(alignment: .leading, spacing: 12) {
            detailRow(
                label: NSLocalizedString("rewards.detail.transactionNumber", comment: ""),
                content: AnyView(transactionNumberContent)
            )
            detailRow(
                label: item.addedToLabel,
                content: AnyView(valueText(item.addedTo))
            )
            if let milestoneText = item.milestoneText {
                detailRow(
                    label: NSLocalizedString("rewards.detail.milestone", comment: ""),
                    content: AnyView(valueText(milestoneText))
                )
            }
            detailRow(
                label: NSLocalizedString("rewards.detail.date", comment: ""),
                content: AnyView(valueText(item.dateText))
            )
            statusRow
            if let investmentId = item.investmentId {
                detailRow(
                    label: NSLocalizedString("rewards.detail.investmentId", comment: ""),
                    content: AnyView(investmentIdContent(investmentId))
                )
            }
        }
    }

    @ViewBuilder
    private var transactionNumberContent: some View {
        HStack(spacing: 8) {
            Text(item.transactionId)
                .font(.blinkerSemiBold(size: 16))
                .foregroundColor(Color.textVeryDarkGray)
                .lineLimit(1)
                .truncationMode(.middle)
            CopyButton(value: item.transactionId)
        }
    }

    private func investmentIdContent(_ investmentId: String) -> some View {
        HStack(spacing: 8) {
            Text(investmentId)
                .font(.blinkerSemiBold(size: 16))
                .foregroundColor(Color.textVeryDarkGray)
                .lineLimit(1)
                .truncationMode(.middle)
            CopyButton(value: investmentId)
        }
    }

    private func valueText(_ text: String) -> some View {
        Text(text)
            .font(.blinkerSemiBold(size: 16))
            .foregroundColor(Color.textVeryDarkGray)
            .multilineTextAlignment(.trailing)
    }

    /// Generic detail row: label left, content right, vertical padding 4.
    private func detailRow(label: String, content: some View) -> some View {
        HStack(alignment: .center, spacing: 12) {
            Text(label)
                .font(.blinker(size: 16))
                .foregroundColor(Color.textDarkBrownGray)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            content
        }
        .padding(.vertical, 4)
    }

    /// Status row — no vertical padding (StatusPill already has its own inset).
    private var statusRow: some View {
        HStack(alignment: .center, spacing: 12) {
            Text(NSLocalizedString("rewards.detail.status", comment: ""))
                .font(.blinker(size: 16))
                .foregroundColor(Color.textDarkBrownGray)
            Spacer(minLength: 8)
            StatusPill(text: item.statusPillText, style: item.statusPillStyle)
        }
    }

    // MARK: - Footer Note

    @ViewBuilder
    private func footerNoteBox(_ note: RewardDetailViewItem.FooterNote) -> some View {
        NoteBox(note: note)
    }
}

// MARK: - Note Box

/// Footer note surface: optional leading icon + paragraph text, optional "Read More".
///
/// Variants:
///  - `.success` (`completed`): green bg, checkmark icon, success-dark text.
///  - `.neutral` (`pending` / informational): neutral bg, optional info icon, soft-300 text.
private struct NoteBox: View {

    let note: RewardDetailViewItem.FooterNote

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .center, spacing: 8) {
                noteIcon
                Text(note.text)
                    .font(.blinker(size: 12))
                    .foregroundColor(Color.alertInformationText)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            if note.showReadMore {
                Button {
                    // TODO: navigate to referral terms / FAQ — wired up by WS6/WS7
                } label: {
                    Text(NSLocalizedString("rewards.detail.readMore", comment: ""))
                        .font(.blinkerSemiBold(size: 14))
                        .foregroundColor(Color.textVeryDarkGray)
                }
            }
        }
        .padding(8)
        .background(noteBackground)
        .cornerRadius(8)
    }

    // MARK: - Private

    @ViewBuilder
    private var noteIcon: some View {
        switch note.style {
        case .success:
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 16))
                .foregroundColor(Color.successDark)
                .frame(width: 16, height: 16)
        case .neutral:
            if note.hasLeadingIcon {
                Image(systemName: "info.circle.fill")
                    .font(.system(size: 16))
                    .foregroundColor(Color.textSoft300)
                    .frame(width: 16, height: 16)
            }
        }
    }

    private var noteBackground: Color {
        switch note.style {
        case .success: return Color.successLighter
        case .neutral: return Color.lockDisclaimerBackground
        }
    }
}
