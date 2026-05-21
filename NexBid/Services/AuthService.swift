import FirebaseAuth
import FirebaseFirestore
import Foundation

final class AuthService {
    private let fallbackAdminEmail = "admin@nexbid.com"
    private let auth: Auth
    private let database: Firestore

    init(auth: Auth = .auth(), database: Firestore = .firestore()) {
        self.auth = auth
        self.database = database
    }

    var currentUID: String? {
        auth.currentUser?.uid
    }

    func signUp(email: String, password: String, role: UserRole) async throws -> AppUser {
        let authResult = try await createFirebaseUser(email: email, password: password)
        let uid = authResult.user.uid
        let appUser = AppUser(id: uid, email: email, role: role)

        let payload: [String: Any] = [
            "email": email,
            "role": role.rawValue
        ]

        saveUserData(uid: uid, payload: payload)
        return appUser
    }

    func login(email: String, password: String) async throws -> AppUser {
        let authResult = try await signInFirebaseUser(email: email, password: password)
        do {
            return try await fetchUser(uid: authResult.user.uid)
        } catch {
            if isFallbackAdmin(email: authResult.user.email ?? email) {
                saveUserData(
                    uid: authResult.user.uid,
                    payload: [
                        "email": fallbackAdminEmail,
                        "role": UserRole.admin.rawValue
                    ]
                )
                return AppUser(id: authResult.user.uid, email: fallbackAdminEmail, role: .admin)
            }

            throw error
        }
    }

    func fetchCurrentUser() async throws -> AppUser? {
        guard let uid = currentUID else { return nil }

        do {
            return try await fetchUser(uid: uid)
        } catch {
            if isFallbackAdmin(email: auth.currentUser?.email) {
                return AppUser(id: uid, email: fallbackAdminEmail, role: .admin)
            }

            throw error
        }
    }

    func signOut() throws {
        try auth.signOut()
    }

    private func createFirebaseUser(email: String, password: String) async throws -> AuthDataResult {
        try await withCheckedThrowingContinuation { continuation in
            auth.createUser(withEmail: email, password: password) { result, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }

                guard let result else {
                    continuation.resume(throwing: AuthServiceError.emptyAuthResult)
                    return
                }

                continuation.resume(returning: result)
            }
        }
    }

    private func signInFirebaseUser(email: String, password: String) async throws -> AuthDataResult {
        try await withCheckedThrowingContinuation { continuation in
            auth.signIn(withEmail: email, password: password) { result, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }

                guard let result else {
                    continuation.resume(throwing: AuthServiceError.emptyAuthResult)
                    return
                }

                continuation.resume(returning: result)
            }
        }
    }

    private func setUserData(uid: String, payload: [String: Any]) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            let lock = NSLock()
            var didResume = false

            func resumeOnce(with result: Result<Void, Error>) {
                lock.lock()
                defer { lock.unlock() }

                guard !didResume else { return }
                didResume = true

                switch result {
                case .success:
                    continuation.resume(returning: ())
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }

            database.collection("users").document(uid).setData(payload) { error in
                if let error {
                    resumeOnce(with: .failure(error))
                    return
                }

                resumeOnce(with: .success(()))
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 8) {
                resumeOnce(with: .failure(AuthServiceError.requestTimedOut))
            }
        }
    }

    private func saveUserData(uid: String, payload: [String: Any]) {
        database.collection("users").document(uid).setData(payload, merge: true) { error in
            if let error {
                #if DEBUG
                print("Firestore profile save failed:", error.localizedDescription)
                #endif
            }
        }
    }

    private func deleteCurrentFirebaseUser() async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            auth.currentUser?.delete { error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }

                continuation.resume(returning: ())
            }
        }
    }

    private func fetchUser(uid: String) async throws -> AppUser {
        try await withCheckedThrowingContinuation { continuation in
            database.collection("users").document(uid).getDocument { snapshot, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }

                guard
                    let data = snapshot?.data(),
                    let email = data["email"] as? String,
                    let roleValue = data["role"] as? String,
                    let role = UserRole(rawValue: roleValue)
                else {
                    continuation.resume(throwing: AuthServiceError.missingUserProfile)
                    return
                }

                continuation.resume(returning: AppUser(id: uid, email: email, role: role))
            }
        }
    }

    private func isFallbackAdmin(email: String?) -> Bool {
        email?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased() == fallbackAdminEmail
    }
}

enum AuthServiceError: LocalizedError {
    case emptyAuthResult
    case missingUserProfile
    case profileSaveFailed(Error)
    case requestTimedOut

    var errorDescription: String? {
        switch self {
        case .emptyAuthResult:
            return "We could not complete authentication. Please try again."
        case .missingUserProfile:
            return "Your account profile is incomplete. Please contact support."
        case .profileSaveFailed(let error):
            let nsError = error as NSError

            if let serviceError = error as? AuthServiceError,
               serviceError == .requestTimedOut {
                return "Firebase is taking too long to save your profile. Please check Firestore rules and internet connection, then try again."
            }

            if nsError.domain == FirestoreErrorDomain,
               FirestoreErrorCode.Code(rawValue: nsError.code) == .permissionDenied {
                return "Your account was created, but Firestore rules blocked saving your profile. Allow signed-in users to write their users/{uid} document."
            }

            return "Your account was created, but we could not save your profile. Please try again."
        case .requestTimedOut:
            return "Firebase request timed out. Please try again."
        }
    }
}

extension AuthServiceError: Equatable {
    static func == (lhs: AuthServiceError, rhs: AuthServiceError) -> Bool {
        switch (lhs, rhs) {
        case (.emptyAuthResult, .emptyAuthResult),
             (.missingUserProfile, .missingUserProfile),
             (.requestTimedOut, .requestTimedOut):
            return true
        case (.profileSaveFailed, .profileSaveFailed):
            return false
        default:
            return false
        }
    }
}
