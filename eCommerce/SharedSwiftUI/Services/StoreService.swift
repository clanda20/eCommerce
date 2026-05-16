//
//  StoreService.swift
//  eCommerce
//

import FirebaseFirestore
import Foundation

final class StoreService {
    private let db = Firestore.firestore()

    func listenForCategories(onChange: @escaping (Result<[Category], Error>) -> Void) -> ListenerRegistration {
        return db.categories.addSnapshotListener { snapshot, error in
            if let error = error {
                onChange(.failure(error))
                return
            }

            let categories = snapshot?.documents.map { Category(data: $0.data()) } ?? []
            onChange(.success(categories))
        }
    }

    func listenForProducts(categoryId: String, onChange: @escaping (Result<[Product], Error>) -> Void) -> ListenerRegistration {
        return db.products(category: categoryId).addSnapshotListener { snapshot, error in
            if let error = error {
                onChange(.failure(error))
                return
            }

            let products = snapshot?.documents.map { Product(data: $0.data()) } ?? []
            onChange(.success(products))
        }
    }

    func listenForFavorites(userId: String, onChange: @escaping (Result<[Product], Error>) -> Void) -> ListenerRegistration {
        return db.collection("users").document(userId).collection("favorites").addSnapshotListener { snapshot, error in
            if let error = error {
                onChange(.failure(error))
                return
            }

            let products = snapshot?.documents.map { Product(data: $0.data()) } ?? []
            onChange(.success(products))
        }
    }

    func setFavorite(_ product: Product, for userId: String, isFavorite: Bool) {
        let ref = db.collection("users").document(userId).collection("favorites").document(product.id)
        if isFavorite {
            ref.setData(Product.modelToData(product: product))
        } else {
            ref.delete()
        }
    }
}
