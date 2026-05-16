//
//  AuthSessionViewModel.swift
//  eCommerce
//

import FirebaseAuth
import FirebaseFirestore
import Foundation

@MainActor
final class AuthSessionViewModel: ObservableObject {
    @Published private(set) var currentUser: FirebaseAuth.User?
    @Published private(set) var appUser = User()
    @Published private(set) var favorites: [Product] = []
    @Published var alert: AppAlert?

    private let auth = Auth.auth()
    private let db = Firestore.firestore()
    private var authHandle: AuthStateDidChangeListenerHandle?
    private var userListener: ListenerRegistration?
    private var favoritesListener: ListenerRegistration?

    var isGuest: Bool {
        currentUser?.isAnonymous ?? true
    }

    var loginButtonTitle: String {
        isGuest ? "Login" : "Logout"
    }

    init() {
        authHandle = auth.addStateDidChangeListener { [weak self] _, user in
            Task { @MainActor in
                self?.currentUser = user
                self?.syncUserListeners(for: user)
                if user == nil {
                    self?.signInAnonymously()
                }
            }
        }

        if auth.currentUser == nil {
            signInAnonymously()
        }
    }

    deinit {
        if let authHandle {
            auth.removeStateDidChangeListener(authHandle)
        }
        userListener?.remove()
        favoritesListener?.remove()
    }

    func signIn(email: String, password: String, completion: @escaping (Bool) -> Void) {
        guard !email.isEmpty, !password.isEmpty else {
            alert = AppAlert(title: "Error", message: "Please fill out all fields.")
            completion(false)
            return
        }

        auth.signIn(withEmail: email, password: password) { [weak self] _, error in
            DispatchQueue.main.async {
                if let error {
                    self?.alert = AppAlert(title: "Login Failed", message: self?.message(for: error) ?? error.localizedDescription)
                    completion(false)
                    return
                }

                completion(true)
            }
        }
    }

    func register(username: String, email: String, password: String, confirmPassword: String, completion: @escaping (Bool) -> Void) {
        guard !username.isEmpty, !email.isEmpty, !password.isEmpty else {
            alert = AppAlert(title: "Error", message: "Please fill out all fields.")
            completion(false)
            return
        }

        guard password == confirmPassword else {
            alert = AppAlert(title: "Error", message: "Passwords do not match.")
            completion(false)
            return
        }

        let saveUser: (FirebaseAuth.User) -> Void = { [weak self] firebaseUser in
            let newUser = User(id: firebaseUser.uid, email: email, username: username, stripeId: "")
            self?.db.collection("users").document(firebaseUser.uid).setData(User.modelToData(user: newUser)) { error in
                DispatchQueue.main.async {
                    if let error {
                        self?.alert = AppAlert(title: "Registration Failed", message: error.localizedDescription)
                        completion(false)
                        return
                    }

                    completion(true)
                }
            }
        }

        if let authUser = auth.currentUser, authUser.isAnonymous {
            let credential = EmailAuthProvider.credential(withEmail: email, password: password)
            authUser.link(with: credential) { [weak self] result, error in
                if let error {
                    DispatchQueue.main.async {
                        self?.alert = AppAlert(title: "Registration Failed", message: self?.message(for: error) ?? error.localizedDescription)
                        completion(false)
                    }
                    return
                }

                guard let user = result?.user else { return }
                saveUser(user)
            }
        } else {
            auth.createUser(withEmail: email, password: password) { [weak self] result, error in
                if let error {
                    DispatchQueue.main.async {
                        self?.alert = AppAlert(title: "Registration Failed", message: self?.message(for: error) ?? error.localizedDescription)
                        completion(false)
                    }
                    return
                }

                guard let user = result?.user else { return }
                saveUser(user)
            }
        }
    }

    func logoutAndReturnToGuest() {
        do {
            try auth.signOut()
            UserService.logoutUser()
            signInAnonymously()
        } catch {
            alert = AppAlert(title: "Logout Failed", message: message(for: error))
        }
    }

    func requireUserFeature(message: String = "This is a user only feature, please create a registered user to take advantage of all our features.") -> Bool {
        guard isGuest else { return true }
        alert = AppAlert(title: "Hi there", message: message)
        return false
    }

    func toggleFavorite(_ product: Product) {
        guard requireUserFeature() else { return }
        let isCurrentlyFavorite = favorites.contains(product)
        StoreService().setFavorite(product, for: appUser.id, isFavorite: !isCurrentlyFavorite)
    }

    func isFavorite(_ product: Product) -> Bool {
        favorites.contains(product)
    }

    private func signInAnonymously() {
        auth.signInAnonymously { [weak self] _, error in
            DispatchQueue.main.async {
                if let error {
                    self?.alert = AppAlert(title: "Error", message: self?.message(for: error) ?? error.localizedDescription)
                }
            }
        }
    }

    private func syncUserListeners(for user: FirebaseAuth.User?) {
        userListener?.remove()
        favoritesListener?.remove()
        appUser = User()
        favorites = []

        guard let user, !user.isAnonymous else { return }

        let userRef = db.collection("users").document(user.uid)
        userListener = userRef.addSnapshotListener { [weak self] snapshot, error in
            DispatchQueue.main.async {
                if let error {
                    self?.alert = AppAlert(title: "Error", message: error.localizedDescription)
                    return
                }

                if let data = snapshot?.data() {
                    self?.appUser = User(data: data)
                }
            }
        }

        favoritesListener = userRef.collection("favorites").addSnapshotListener { [weak self] snapshot, error in
            DispatchQueue.main.async {
                if let error {
                    self?.alert = AppAlert(title: "Error", message: error.localizedDescription)
                    return
                }

                self?.favorites = snapshot?.documents.map { Product(data: $0.data()) } ?? []
            }
        }
    }

    private func message(for error: Error) -> String {
        guard let code = AuthErrorCode(rawValue: error._code) else {
            return error.localizedDescription
        }

        return code.errorMessage
    }
}
