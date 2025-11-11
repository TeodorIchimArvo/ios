//
//  UIResponder+Extensions.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import UIKit

extension UIResponder {
    private weak static var _currentFirstResponder: UIResponder? = nil
    
    public static var currentFirstResponder: UIResponder? {
        _currentFirstResponder = nil
        UIApplication.shared.sendAction(#selector(findFirstResponder(_:)), to: nil, from: nil, for: nil)
        return _currentFirstResponder
    }
    
    @objc internal func findFirstResponder(_ sender: Any) {
        UIResponder._currentFirstResponder = self
    }
}

