//
//  PropertyDetailView.swift
//  Arvo
//
//  Created by Farid Shabonov on 05.09.2025.
//

import SwiftUI
import DesignSystem

struct PropertyDetailView: View {
    var propertyId: String
    
    var body: some View {
        Text("Selected property: \(propertyId)")
    }
}
