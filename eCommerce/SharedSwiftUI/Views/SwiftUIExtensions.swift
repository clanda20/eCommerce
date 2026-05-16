//
//  SwiftUIExtensions.swift
//  eCommerce
//

import Foundation

extension Double {
    var currencyString: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        return formatter.string(from: self as NSNumber) ?? "$0.00"
    }
}

extension Product: Identifiable {}
extension Category: Identifiable {}
