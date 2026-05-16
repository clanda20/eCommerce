//
//  HomeViewModel.swift
//  eCommerce
//

import FirebaseFirestore
import Foundation

@MainActor
final class HomeViewModel: ObservableObject {
    @Published private(set) var categories: [Category] = []
    @Published private(set) var isLoading = false
    @Published var alert: AppAlert?

    private let service = StoreService()
    private var listener: ListenerRegistration?
    private var isShowingFallbackCategories = false

    func startListening() {
        guard listener == nil else { return }
        isLoading = true

        listener = service.listenForCategories { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false

                switch result {
                case .success(let categories):
                    if categories.isEmpty {
                        self?.showFallbackCategories()
                    } else {
                        self?.isShowingFallbackCategories = false
                        self?.categories = categories
                    }
                case .failure(let error):
                    self?.alert = AppAlert(title: "Categories Unavailable", message: error.localizedDescription)
                    self?.showFallbackCategories()
                }
            }
        }
    }

    func stopListening() {
        listener?.remove()
        listener = nil
    }

    private func showFallbackCategories() {
        guard categories.isEmpty || isShowingFallbackCategories else { return }
        isShowingFallbackCategories = true
        categories = [
            Category(name: "Portraits", id: "portraits", imgUrl: "", timeStamp: Timestamp()),
            Category(name: "Landscape View", id: "landscape", imgUrl: "", timeStamp: Timestamp()),
            Category(name: "Water", id: "water", imgUrl: "", timeStamp: Timestamp()),
            Category(name: "Aerial", id: "aerial", imgUrl: "", timeStamp: Timestamp())
        ]
    }
}
