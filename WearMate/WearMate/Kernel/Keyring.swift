import Foundation
import Observation
import FirebaseAuth

@Observable
final class Keyring {
    private(set) var uid: String?
    private(set) var email: String = ""
    private(set) var alias: String = ""
    var onShift: ((String?, String?) -> Void)?
    private var tether: AuthStateDidChangeListenerHandle?

    var inside: Bool { uid != nil }

    func wake() {
        guard tether == nil else { return }
        tether = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            guard let self else { return }
            let before = self.uid
            self.uid = user?.uid
            self.email = user?.email ?? ""
            self.alias = user?.displayName ?? ""
            if before != self.uid { self.onShift?(before, self.uid) }
        }
    }

    func enter(_ mail: String, _ pass: String) async throws {
        try await Auth.auth().signIn(withEmail: mail.trimmingCharacters(in: .whitespaces), password: pass)
    }

    func enroll(_ name: String, _ mail: String, _ pass: String) async throws {
        let r = try await Auth.auth().createUser(withEmail: mail.trimmingCharacters(in: .whitespaces), password: pass)
        let n = name.trimmingCharacters(in: .whitespaces)
        if !n.isEmpty {
            let c = r.user.createProfileChangeRequest()
            c.displayName = n
            try? await c.commitChanges()
            alias = n
        }
    }

    func leave() {
        try? Auth.auth().signOut()
    }

    func erase(pass: String?) async throws {
        guard let user = Auth.auth().currentUser else { return }
        if let pass, let mail = user.email {
            try await user.reauthenticate(with: EmailAuthProvider.credential(withEmail: mail, password: pass))
        }
        try await user.delete()
    }

    static func needsFresh(_ error: Error) -> Bool {
        (error as NSError).code == AuthErrorCode.requiresRecentLogin.rawValue
    }

    static func plain(_ error: Error) -> String {
        switch AuthErrorCode(rawValue: (error as NSError).code) {
        case .invalidEmail: "Check the email address."
        case .emailAlreadyInUse: "This email already has an account."
        case .weakPassword: "Use at least 6 characters."
        case .wrongPassword, .invalidCredential, .userNotFound: "Email or password is incorrect."
        case .networkError: "No connection. Try again."
        case .tooManyRequests: "Too many tries. Wait a moment."
        case .internalError, .operationNotAllowed: "Sign up is unavailable right now. Try again later."
        default: error.localizedDescription
        }
    }
}
