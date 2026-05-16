//
//  CartViewModel.swift
//  eCommerce
//

import Foundation

@MainActor
final class CartViewModel: ObservableObject {
    @Published private(set) var items: [Product] = []

    var subtotal: Int {
        items.reduce(0) { $0 + Int($1.price * 100) }
    }

    var processingFees: Int {
        guard subtotal > 0 else { return 0 }
        return Int(Double(subtotal) * 0.029) + 30
    }

    var shippingFees: Int {
        0
    }

    var total: Int {
        subtotal + processingFees + shippingFees
    }

    func add(_ product: Product) {
        StripeCart.addItemToCart(item: product)
        syncFromLegacyCart()
    }

    func remove(_ product: Product) {
        StripeCart.removeItemFromCart(item: product)
        syncFromLegacyCart()
    }

    func clear() {
        StripeCart.clearCart()
        syncFromLegacyCart()
    }

    func syncFromLegacyCart() {
        items = StripeCart.cartItems
    }
}
