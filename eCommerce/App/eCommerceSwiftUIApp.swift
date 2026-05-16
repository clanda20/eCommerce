//
//  eCommerceSwiftUIApp.swift
//  eCommerce
//
//  SwiftUI entry point for the customer app.
//

import SwiftUI
import FirebaseCore

@main
struct eCommerceSwiftUIApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var session = AuthSessionViewModel()
    @StateObject private var cart = CartViewModel()

    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(session)
                .environmentObject(cart)
        }
    }
}
