//
//  RootView.swift
//  eCommerce
//

import SwiftUI

struct RootView: View {
    @EnvironmentObject private var session: AuthSessionViewModel
    @EnvironmentObject private var cart: CartViewModel
    @State private var showingAuth = false
    @State private var showingCheckout = false

    var body: some View {
        NavigationView {
            HomeView()
                .navigationTitle("eCommerce")
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button {
                            handleLoginLogout()
                        } label: {
                            Label(session.loginButtonTitle, systemImage: session.isGuest ? "person.crop.circle" : "rectangle.portrait.and.arrow.right")
                        }
                    }

                    ToolbarItemGroup(placement: .navigationBarTrailing) {
                        NavigationLink {
                            ProductsView(viewModel: ProductsViewModel(category: nil, showFavorites: true))
                        } label: {
                            Label("Favorites", systemImage: "star")
                        }
                        .disabled(session.isGuest)

                        Button {
                            showingCheckout = true
                        } label: {
                            Label("Cart", systemImage: cart.items.isEmpty ? "cart" : "cart.fill")
                        }
                    }
                }
                .sheet(isPresented: $showingAuth) {
                    AuthFlowView()
                }
                .sheet(isPresented: $showingCheckout) {
                    NavigationView {
                        CheckoutView()
                    }
                }
        }
        .navigationViewStyle(.stack)
        .tint(Color(uiColor: AppColors.Blue))
        .alert(item: $session.alert) { alert in
            Alert(title: Text(alert.title), message: Text(alert.message), dismissButton: .default(Text("OK")))
        }
    }

    private func handleLoginLogout() {
        if session.isGuest {
            showingAuth = true
        } else {
            session.logoutAndReturnToGuest()
            showingAuth = true
        }
    }
}
