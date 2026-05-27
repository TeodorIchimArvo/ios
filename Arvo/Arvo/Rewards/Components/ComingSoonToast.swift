//
//  ComingSoonToast.swift
//  Arvo
//
//  Small overlay capsule used to acknowledge taps on actions that aren't
//  wired up yet (e.g. "Apply to Investment"). The view-model owns the
//  visibility flag; this view is pure presentation.
//

import DesignSystem
import SwiftUI

struct ComingSoonToast: View {
    var body: some View {
        Text(NSLocalizedString("rewards.comingSoon.toast", comment: ""))
            .font(.blinkerSemiBold(size: 14))
            .foregroundColor(.white)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(Color.textVeryDarkGray)
            .clipShape(Capsule())
            .shadow(color: Color.black.opacity(0.15), radius: 8, x: 0, y: 4)
            .transition(.move(edge: .bottom).combined(with: .opacity))
    }
}
