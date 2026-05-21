import Combine
import FirebaseAuth
import FirebaseFirestore
import Foundation

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var currentUser: AppUser?
    @Published var isLoading = false
    @Published var isRestoringSession = true
    @Published var errorMessage: String?

    private let authService: AuthService
    private var didRestoreSession = false

    var isAuthenticated: Bool {
        currentUser != nil
    }

    init(authService: AuthService? = nil) {
        self.authService = authService ?? AuthService()
    }

    func restoreSession() {
        guard !didRestoreSession else {
            isRestoringSession = false
            return
        }
        didRestoreSession = true

        Task {
            defer { isRestoringSession = false }

            do {
                currentUser = try await authService.fetchCurrentUser()
            } catch {
                try? authService.signOut()
                currentUser = nil
            }
        }
    }

    func signUp(email: String, password: String, role: UserRole) async {
        guard validate(email: email, password: password) else { return }

        errorMessage = nil
        isLoading = true

        do {
            let user = try await authService.signUp(
                email: email.trimmingCharacters(in: .whitespacesAndNewlines),
                password: password,
                role: role
            )
            currentUser = user
        } catch {
            errorMessage = friendlyMessage(for: error)
        }

        isLoading = false
    }

    func login(email: String, password: String) async {
        guard validate(email: email, password: password) else { return }

        await performAuthAction {
            self.currentUser = try await self.authService.login(
                email: email.trimmingCharacters(in: .whitespacesAndNewlines),
                password: password
            )
        }
    }

    func signOut() {
        do {
            try authService.signOut()
            currentUser = nil
            errorMessage = nil
        } catch {
            errorMessage = "We could not sign you out. Please try again."
        }
    }

    private func performAuthAction(_ action: @escaping () async throws -> Void) async {
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }

        do {
            try await action()
        } catch {
            errorMessage = friendlyMessage(for: error)
        }
    }

    private func validate(email: String, password: String) -> Bool {
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedEmail.isEmpty else {
            errorMessage = "Please enter your email address."
            return false
        }

        guard trimmedEmail.contains("@"), trimmedEmail.contains(".") else {
            errorMessage = "Please enter a valid email address."
            return false
        }

        guard password.count >= 6 else {
            errorMessage = "Password must be at least 6 characters."
            return false
        }

        errorMessage = nil
        return true
    }

    private func friendlyMessage(for error: Error) -> String {
        let nsError = error as NSError

        #if DEBUG
        print("Auth error:", nsError.domain, nsError.code, nsError.localizedDescription, nsError.userInfo)
        #endif

        if let serviceError = error as? AuthServiceError {
            return serviceError.localizedDescription
        }

        guard nsError.domain == AuthErrorDomain,
              let code = AuthErrorCode(rawValue: nsError.code)
        else {
            if nsError.domain == FirestoreErrorDomain,
               let firestoreCode = FirestoreErrorCode.Code(rawValue: nsError.code) {
                return friendlyFirestoreMessage(for: firestoreCode)
            }

            return error.localizedDescription
        }

        switch code {
        case .appNotAuthorized:
            return "Firebase does not authorize this iOS app. In Firebase Console, add an iOS app with bundle id \(bundleIdentifierText) in project \(firebaseProjectText), then download and replace GoogleService-Info.plist."
        case .invalidAPIKey:
            return "Firebase API key is invalid. Download a fresh GoogleService-Info.plist from Firebase Console."
        case .invalidEmail:
            return "Please enter a valid email address."
        case .wrongPassword:
            return "The password is incorrect. Please try again."
        case .invalidCredential:
            return "The email or password is incorrect. Please check and try again."
        case .userNotFound:
            return "No account was found for this email."
        case .emailAlreadyInUse:
            return "An account already exists with this email."
        case .operationNotAllowed:
            return "Email/password login is not enabled in Firebase. Enable it in Firebase Console > Authentication > Sign-in method."
        case .weakPassword:
            return "Please choose a stronger password with at least 6 characters."
        case .networkError:
            return "Network error. Please check your connection and try again."
        case .userDisabled:
            return "This account has been disabled in Firebase."
        case .tooManyRequests:
            return "Too many attempts. Please wait a moment and try again."
        case .rejectedCredential:
            return "Firebase rejected this credential. Please check the email and password."
        case .adminRestrictedOperation:
            return "Firebase blocked this operation. Check Authentication settings and project restrictions."
        case .recaptchaNotEnabled,
             .missingRecaptchaToken,
             .invalidRecaptchaToken,
             .invalidRecaptchaAction,
             .missingClientType,
             .missingRecaptchaVersion,
             .invalidRecaptchaVersion,
             .invalidReqType,
             .recaptchaSDKNotLinked,
             .recaptchaSiteKeyMissing,
             .recaptchaActionCreationFailed:
            return "Firebase App Verification failed on the simulator. In Firebase Console, enable Email/Password auth and check Authentication > Settings > Authorized domains."
        case .keychainError:
            return "Simulator keychain error. Please erase simulator content and settings, then try again."
        case .internalError:
            return firebaseInternalErrorMessage(from: nsError)
        default:
            return "Firebase Auth error \(nsError.code): \(nsError.localizedDescription)"
        }
    }

    private func firebaseInternalErrorMessage(from error: NSError) -> String {
        if let backendMessage = firebaseBackendMessage(from: error.userInfo) {
            return "Firebase backend error: \(backendMessage)"
        }

        if let underlyingError = error.userInfo[NSUnderlyingErrorKey] as? NSError,
           let backendMessage = firebaseBackendMessage(from: underlyingError.userInfo) {
            return "Firebase backend error: \(backendMessage)"
        }

        return "Firebase internal error 17999. Open the Xcode console and check the printed Auth error userInfo for the backend reason."
    }

    private func firebaseBackendMessage(from userInfo: [String: Any]) -> String? {
        if let response = userInfo["FIRAuthErrorUserInfoDeserializedResponseKey"] as? [String: Any] {
            if let message = response["message"] as? String {
                return message
            }

            if let error = response["error"] as? [String: Any],
               let message = error["message"] as? String {
                return message
            }
        }

        if let failureReason = userInfo[NSLocalizedFailureReasonErrorKey] as? String {
            return failureReason
        }

        if let description = userInfo[NSLocalizedDescriptionKey] as? String,
           !description.contains("internal error") {
            return description
        }

        return nil
    }

    private var bundleIdentifierText: String {
        Bundle.main.bundleIdentifier ?? "anim.NexBid"
    }

    private var firebaseProjectText: String {
        guard
            let path = Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist"),
            let plist = NSDictionary(contentsOfFile: path),
            let projectID = plist["PROJECT_ID"] as? String
        else {
            return "nexbid-65772"
        }

        return projectID
    }

    private func friendlyFirestoreMessage(for code: FirestoreErrorCode.Code) -> String {
        switch code {
        case .permissionDenied:
            return "Firestore permission denied. Update your Firestore rules to allow this signed-in user to read and write their profile."
        case .unauthenticated:
            return "Firebase session expired. Please login again."
        case .unavailable:
            return "Firestore is temporarily unavailable. Please try again."
        default:
            return "Could not read or save your user profile. Please try again."
        }
    }
}
