//
//  ProductsViewModel.swift
//  eCommerce
//

import FirebaseFirestore
import Foundation

@MainActor
final class ProductsViewModel: ObservableObject {
    @Published private(set) var products: [Product] = []
    @Published private(set) var isLoading = false
    @Published var alert: AppAlert?

    private let category: Category?
    private let showFavorites: Bool
    private let service = StoreService()
    private var listener: ListenerRegistration?

    var title: String {
        showFavorites ? "Favorites" : (category?.name ?? "Products")
    }

    var emptyMessage: String {
        showFavorites ? "No favorites yet." : "No products in \(category?.name ?? "this category") yet."
    }

    init(category: Category?, showFavorites: Bool = false) {
        self.category = category
        self.showFavorites = showFavorites
    }

    func startListening(userId: String?) {
        guard listener == nil else { return }

        if showFavorites {
            guard let userId, !userId.isEmpty else {
                products = []
                return
            }

            isLoading = true
            listener = service.listenForFavorites(userId: userId) { [weak self] result in
                self?.handle(result)
            }
            return
        }

        guard let category else { return }
        isLoading = true
        listener = service.listenForProducts(categoryId: category.id) { [weak self] result in
            self?.handle(result)
        }
    }

    func stopListening() {
        listener?.remove()
        listener = nil
    }

    private func handle(_ result: Result<[Product], Error>) {
        DispatchQueue.main.async {
            self.isLoading = false

            switch result {
            case .success(let products):
                self.products = products
            case .failure(let error):
                self.alert = AppAlert(title: "Products Unavailable", message: error.localizedDescription)
            }
        }
    }
}
