//
//  ScrollableBottomSheetExample.swift
//  DesignSystem
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI

// MARK: - Scrollable Bottom Sheet Example
struct ScrollableBottomSheetExample: View {
    @State private var isExpanded = false
    
    var body: some View {
        ZStack {
            // Background
            Color.blue.opacity(0.3)
                .ignoresSafeArea()
            
            ScrollableBottomSheet(
                isExpanded: $isExpanded,
                collapsedHeight: 200,
                expandedHeight: 0.7
            ) {
                VStack(spacing: 16) {
                    Text("Bottom Sheet Content")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    HStack(spacing: 12) {
                        Button("Filter 1") { }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(20)
                        
                        Button("Filter 2") { }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Color.gray)
                            .foregroundColor(.white)
                            .cornerRadius(20)
                        
                        Spacer()
                    }
                    
                    ForEach(0..<20, id: \.self) { index in
                        HStack {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.gray.opacity(0.3))
                                .frame(width: 60, height: 60)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Item \(index + 1)")
                                    .font(.headline)
                                Text("Description for item \(index + 1)")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                        }
                        .padding(.horizontal, 16)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }
}

#Preview {
    ScrollableBottomSheetExample()
}
