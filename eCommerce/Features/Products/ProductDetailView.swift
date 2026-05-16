//
//  ProductDetailView.swift
//  eCommerce
//

import SwiftUI

struct ProductDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var session: AuthSessionViewModel
    @EnvironmentObject private var cart: CartViewModel
    let product: Product

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    RemoteProductImage(urlString: product.imageUrl)
                        .frame(maxWidth: .infinity)
                        .frame(height: 320)

                    VStack(alignment: .leading, spacing: 12) {
                        Text(product.name)
                            .font(.title2.weight(.semibold))
                            .foregroundStyle(Color(uiColor: AppColors.Blue))

                        Text(product.price.currencyString)
                            .font(.title3.weight(.bold))

                        Text(product.productDescription)
                            .font(.body)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal)

                    Button {
                        guard session.requireUserFeature() else { return }
                        cart.add(product)
                        dismiss()
                    } label: {
                        Label("Add to Cart", systemImage: "cart.badge.plus")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .padding(.horizontal)
                }
                .padding(.bottom, 24)
            }
            .navigationTitle("Product")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
        }
        .navigationViewStyle(.stack)
    }
}
