//
//  CheckoutView.swift
//  eCommerce
//

import SwiftUI

struct CheckoutView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var cart: CartViewModel
    @State private var alert: AppAlert?

    var body: some View {
        List {
            Section {
                if cart.items.isEmpty {
                    Text("Your cart is empty.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(cart.items, id: \.id) { product in
                        CartItemRow(product: product) {
                            cart.remove(product)
                        }
                    }
                }
            }

            Section {
                SummaryRow(title: "Subtotal", value: cart.subtotal.penniesToFormattedCurrency())
                SummaryRow(title: "Processing Fee", value: cart.processingFees.penniesToFormattedCurrency())
                SummaryRow(title: "Shipping", value: cart.shippingFees.penniesToFormattedCurrency())
                SummaryRow(title: "Total", value: cart.total.penniesToFormattedCurrency(), isTotal: true)
            }

            Section {
                Button {
                    placeOrder()
                } label: {
                    Label("Place Order", systemImage: "checkmark.circle")
                }
                .disabled(cart.items.isEmpty)

                Button {
                    alert = AppAlert(title: "Payment Update Needed", message: "The old Stripe payment flow was removed because it is no longer supported by current Stripe SDKs.")
                } label: {
                    Label("Payment Disabled", systemImage: "creditcard")
                }
            }
        }
        .navigationTitle("Checkout")
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Close") {
                    dismiss()
                }
            }
        }
        .onAppear {
            cart.syncFromLegacyCart()
        }
        .alert(item: $alert) { alert in
            Alert(title: Text(alert.title), message: Text(alert.message), dismissButton: .default(Text("OK")))
        }
    }

    private func placeOrder() {
        guard !cart.items.isEmpty else {
            alert = AppAlert(title: "Cart Empty", message: "Add a product before placing an order.")
            return
        }

        cart.clear()
        alert = AppAlert(title: "Order Saved", message: "The cart flow is working. Payment needs a modern Stripe PaymentIntent backend before live charging is enabled.")
    }
}

private struct CartItemRow: View {
    let product: Product
    let onRemove: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            RemoteProductImage(urlString: product.imageUrl)
                .frame(width: 72, height: 72)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            VStack(alignment: .leading, spacing: 6) {
                Text(product.name)
                    .font(.headline)
                    .lineLimit(2)

                Text(product.price.currencyString)
                    .font(.subheadline.weight(.semibold))
            }

            Spacer()

            Button(action: onRemove) {
                Image(systemName: "trash")
                    .foregroundStyle(Color(uiColor: AppColors.Red))
            }
            .buttonStyle(.borderless)
        }
        .padding(.vertical, 4)
    }
}

private struct SummaryRow: View {
    let title: String
    let value: String
    var isTotal = false

    var body: some View {
        HStack {
            Text(title)
            Spacer()
            Text(value)
                .fontWeight(isTotal ? .bold : .regular)
        }
        .font(isTotal ? .headline : .body)
    }
}
