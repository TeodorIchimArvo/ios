//
//  PropertyData.swift
//  Arvo
//
//  Created by Farid Shabonov on 17.09.2025.
//

import Foundation
import CoreLocation
import UIKit

// MARK: - Property Data Model
struct PropertyData: Identifiable {
    let id = UUID()
    let coordinate: CLLocationCoordinate2D
    let title: String
    let subtitle: String
    let price: String
    let type: PropertyType
    let features: [String]
    
    enum PropertyType: String, CaseIterable {
        case apartment = "Apartment"
        case villa = "Villa"
        case townhouse = "Townhouse"
        case penthouse = "Penthouse"
        
        var icon: String {
            switch self {
            case .apartment: return "building.2.fill"
            case .villa: return "house.fill"
            case .townhouse: return "building.2.crop.circle.fill"
            case .penthouse: return "crown.fill"
            }
        }
        
        var color: UIColor {
            switch self {
            case .apartment: return UIColor.systemBlue
            case .villa: return UIColor.systemGreen
            case .townhouse: return UIColor.systemOrange
            case .penthouse: return UIColor.systemPurple
            }
        }
    }
}
