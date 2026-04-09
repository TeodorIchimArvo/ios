//
//  KYCNoticeSheets.swift
//  Arvo
//
//  Created by Konrad on 08.04.2026.
//
//  Convenience factories for the KYC notice sheets shown in the wallet,
//  property checkout, and other surfaces that require KYC verification.

import SwiftUI
import DesignSystem

enum KYCNoticeSheetType {
    case notVerifiedYet(getVerified: () -> Void, doThisLater: () -> Void)
    case documentExpiring(updateDocuments: () -> Void, remindLater: () -> Void)
    case accountFrozen(contactSupport: () -> Void)
}

extension KYCNoticeSheet {
    init(type: KYCNoticeSheetType) {
        switch type {
        case .notVerifiedYet(let getVerified, let doThisLater):
            self.init(
                iconSystemName: "doc.text",
                title: "Account is Not Verified yet",
                subtitle: "DFSA regulations require us to verify your identity and address before you are able to invest on Arvo",
                buttons: [
                    .primary(title: "Get Verified", action: getVerified),
                    .secondary(title: "Do This Later", action: doThisLater)
                ]
            )
        case .documentExpiring(let updateDocuments, let remindLater):
            self.init(
                iconSystemName: "doc.text",
                title: "Document Expiring",
                subtitle: "One or more of your KYC documents will expire soon. Please update them to avoid any interruptions to your account.",
                buttons: [
                    .primary(title: "Update Documents", action: updateDocuments),
                    .secondary(title: "Remind Me Later", action: remindLater)
                ]
            )
        case .accountFrozen(let contactSupport):
            self.init(
                iconSystemName: "doc.text",
                title: "Your account was frozen",
                subtitle: "Please check your inbox for messages from our support",
                buttons: [
                    .secondary(title: "Contact Support", action: contactSupport)
                ]
            )
        }
    }
}

#Preview("Not Verified Yet") {
    KYCNoticeSheet(type: .notVerifiedYet(getVerified: {}, doThisLater: {}))
}

#Preview("Document Expiring") {
    KYCNoticeSheet(type: .documentExpiring(updateDocuments: {}, remindLater: {}))
}

#Preview("Account Frozen") {
    KYCNoticeSheet(type: .accountFrozen(contactSupport: {}))
}
