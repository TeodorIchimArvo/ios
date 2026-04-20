import DesignSystem
import SwiftUI

struct RewardsView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var path: [WalletNavigation]
    
    var body: some View {
        VStack(spacing: 0) {
            headerView
            
            ScrollView {
                VStack(spacing: 0) {
                    Color.clear
                        .frame(height: 1)
                }
                .padding(.top, 24)
                .padding(.bottom, 100)
            }
        }
        .background(Color(hex: "#F4F4F1"))
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
    }
    
    private var headerView: some View {
        HStack(spacing: 12) {
            CircledButton(type: .back) {
                dismiss()
            }

            Text("Arvo Points")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(Color(hex: "#252322"))
            
            Spacer()
            
            HStack(spacing: 12) {
                CircledButton(type: .bell, badgeCount: 0) {
                    // TODO: Handle notifications
                }
                
                CircledButton(type: .cart, badgeCount: 0) {
                    path.append(.cart)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }
}
