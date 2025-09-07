//
//  Country.swift
//  DesignSystem
//
//  Created by Konrad on 07.09.2025.
//

import Foundation

// MARK: - Country Model
public struct Country: Identifiable, Hashable {
    public let id = UUID()
    public let name: String
    public let code: String
    public let flag: String
    public let phoneCode: String
    
    public init(name: String, code: String, flag: String, phoneCode: String) {
        self.name = name
        self.code = code
        self.flag = flag
        self.phoneCode = phoneCode
    }
}

// MARK: - Sample Countries Data
public extension Country {
    static let sampleCountries: [Country] = [
        Country(name: "United Arab Emirates", code: "AE", flag: "🇦🇪", phoneCode: "+971"),
        Country(name: "United States", code: "US", flag: "🇺🇸", phoneCode: "+1"),
        Country(name: "United Kingdom", code: "GB", flag: "🇬🇧", phoneCode: "+44"),
        Country(name: "Germany", code: "DE", flag: "🇩🇪", phoneCode: "+49"),
        Country(name: "France", code: "FR", flag: "🇫🇷", phoneCode: "+33"),
        Country(name: "Canada", code: "CA", flag: "🇨🇦", phoneCode: "+1"),
        Country(name: "Australia", code: "AU", flag: "🇦🇺", phoneCode: "+61"),
        Country(name: "Japan", code: "JP", flag: "🇯🇵", phoneCode: "+81"),
        Country(name: "South Korea", code: "KR", flag: "🇰🇷", phoneCode: "+82"),
        Country(name: "Singapore", code: "SG", flag: "🇸🇬", phoneCode: "+65")
    ]
}
