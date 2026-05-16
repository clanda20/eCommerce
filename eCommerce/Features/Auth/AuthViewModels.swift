//
//  AuthViewModels.swift
//  eCommerce
//

import Foundation

@MainActor
final class LoginViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var isLoading = false
}

@MainActor
final class RegisterViewModel: ObservableObject {
    @Published var username = ""
    @Published var email = ""
    @Published var password = ""
    @Published var confirmPassword = ""
    @Published var isLoading = false

    var passwordsMatch: Bool {
        !password.isEmpty && password == confirmPassword
    }
}
