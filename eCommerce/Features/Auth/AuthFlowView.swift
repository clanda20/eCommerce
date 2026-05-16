//
//  AuthFlowView.swift
//  eCommerce
//

import SwiftUI

struct AuthFlowView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTab = 0

    var body: some View {
        NavigationView {
            VStack(spacing: 18) {
                Picker("Mode", selection: $selectedTab) {
                    Text("Login").tag(0)
                    Text("Register").tag(1)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                if selectedTab == 0 {
                    LoginView {
                        dismiss()
                    }
                } else {
                    RegisterView {
                        dismiss()
                    }
                }
            }
            .padding(.top, 18)
            .navigationTitle(selectedTab == 0 ? "Login" : "Register")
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

private struct LoginView: View {
    @EnvironmentObject private var session: AuthSessionViewModel
    @StateObject private var viewModel = LoginViewModel()
    let onSuccess: () -> Void

    var body: some View {
        Form {
            Section {
                TextField("Email", text: $viewModel.email)
                    .textContentType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)

                SecureField("Password", text: $viewModel.password)
                    .textContentType(.password)
            }

            Section {
                Button {
                    login()
                } label: {
                    HStack {
                        Text("Login")
                        if viewModel.isLoading {
                            Spacer()
                            ProgressView()
                        }
                    }
                }
                .disabled(viewModel.isLoading)
            }
        }
    }

    private func login() {
        viewModel.isLoading = true
        session.signIn(email: viewModel.email, password: viewModel.password) { success in
            viewModel.isLoading = false
            if success {
                onSuccess()
            }
        }
    }
}

private struct RegisterView: View {
    @EnvironmentObject private var session: AuthSessionViewModel
    @StateObject private var viewModel = RegisterViewModel()
    let onSuccess: () -> Void

    var body: some View {
        Form {
            Section {
                TextField("Name", text: $viewModel.username)
                    .textContentType(.name)

                TextField("Email", text: $viewModel.email)
                    .textContentType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)

                SecureField("Password", text: $viewModel.password)
                    .textContentType(.newPassword)

                HStack {
                    SecureField("Confirm Password", text: $viewModel.confirmPassword)
                        .textContentType(.newPassword)

                    if !viewModel.confirmPassword.isEmpty {
                        Image(systemName: viewModel.passwordsMatch ? "checkmark.circle.fill" : "xmark.circle.fill")
                            .foregroundStyle(viewModel.passwordsMatch ? .green : .red)
                    }
                }
            }

            Section {
                Button {
                    register()
                } label: {
                    HStack {
                        Text("Create Account")
                        if viewModel.isLoading {
                            Spacer()
                            ProgressView()
                        }
                    }
                }
                .disabled(viewModel.isLoading)
            }
        }
    }

    private func register() {
        viewModel.isLoading = true
        session.register(
            username: viewModel.username,
            email: viewModel.email,
            password: viewModel.password,
            confirmPassword: viewModel.confirmPassword
        ) { success in
            viewModel.isLoading = false
            if success {
                onSuccess()
            }
        }
    }
}
