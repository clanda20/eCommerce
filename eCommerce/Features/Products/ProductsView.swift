//
//  ProductsView.swift
//  eCommerce
//

import SwiftUI

struct ProductsView: View {
    @EnvironmentObject private var session: AuthSessionViewModel
    @EnvironmentObject private var cart: CartViewModel
    @StateObject var viewModel: ProductsViewModel
    @State private var selectedProduct: Product?

    var body: some View {
        List {
            if viewModel.products.isEmpty && !viewModel.isLoading {
                Text(viewModel.emptyMessage)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .listRowBackground(Color.clear)
            }

            ForEach(viewModel.products, id: \.id) { product in
                ProductRow(
                    product: product,
                    isFavorite: session.isFavorite(product),
                    onFavorite: {
                        session.toggleFavorite(product)
                    },
                    onAddToCart: {
                        addToCart(product)
                    }
                )
                .contentShape(Rectangle())
                .onTapGesture {
                    selectedProduct = product
                }
            }
        }
        .listStyle(.plain)
        .navigationTitle(viewModel.title)
        .overlay {
            if viewModel.isLoading {
                ProgressView()
            }
        }
        .onAppear {
            viewModel.startListening(userId: session.appUser.id)
        }
        .onDisappear {
            viewModel.stopListening()
        }
        .sheet(item: $selectedProduct) { product in
            ProductDetailView(product: product)
        }
        .alert(item: $viewModel.alert) { alert in
            Alert(title: Text(alert.title), message: Text(alert.message), dismissButton: .default(Text("OK")))
        }
    }

    private func addToCart(_ product: Product) {
        guard session.requireUserFeature() else { return }
        cart.add(product)
    }
}

private struct ProductRow: View {
    let product: Product
    let isFavorite: Bool
    let onFavorite: () -> Void
    let onAddToCart: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            RemoteProductImage(urlString: product.imageUrl)
                .frame(width: 112, height: 112)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            VStack(alignment: .leading, spacing: 8) {
                Text(product.name)
                    .font(.headline)
                    .foregroundStyle(Color(uiColor: AppColors.Blue))
                    .lineLimit(2)

                Text(product.productDescription)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)

                Text(product.price.currencyString)
                    .font(.subheadline.weight(.semibold))
            }

            Spacer(minLength: 8)

            VStack(spacing: 14) {
                Button(action: onFavorite) {
                    Image(systemName: isFavorite ? "star.fill" : "star")
                }
                .buttonStyle(.borderless)

                Button(action: onAddToCart) {
                    Image(systemName: "cart.badge.plus")
                }
                .buttonStyle(.borderless)
            }
            .font(.title3)
        }
        .padding(.vertical, 8)
    }
}
