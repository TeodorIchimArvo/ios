//
//  PropertyDetailContactSection.swift
//  Arvo
//

import DesignSystem
import SwiftUI

struct PropertyDetailContactSection: View {

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Have more questions about this property?")
                .font(.blinkerSemiBold(size: 18))
                .foregroundStyle(Color.textVeryDarkGray)

            Button {
                // TODO: Open messaging / support chat
            } label: {
                HStack(spacing: 8) {
                    Spacer()
                    Image(systemName: "message")
                        .font(.system(size: 16))
                        .foregroundStyle(Color.white)
                    Text("Message Us")
                        .font(.blinkerSemiBold(size: 16))
                        .foregroundStyle(Color.white)
                    Spacer()
                }
                .frame(height: 44)
                .background(Color.primaryOrange)
                .cornerRadius(12)
            }
            .buttonStyle(.plain)
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.outline1.opacity(0.4), lineWidth: 1)
        )
    }
}
