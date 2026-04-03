import Foundation

enum SignUpState {
    case idle
    case loading
    case success
    case error(String)
}

final class SignUpViewModel {
    enum StateChange {
        case loadingChanged(Bool)
        case error(String?)
        case success
    }

    private var isLoading = false
    private var errorMessage: String?
    private var isSuccess = false

    private var onStateChange: ((StateChange) -> Void)?

    private let authService: AuthServicing

    init(authService: AuthServicing = DefaultAuthService()) {
        self.authService = authService
    }

    func setStateChangeHandler(_ handler: @escaping (StateChange) -> Void) {
        onStateChange = handler
    }

    var currentIsLoading: Bool {
        return isLoading
    }

    var currentErrorMessage: String? {
        return errorMessage
    }

    var currentIsSuccess: Bool {
        return isSuccess
    }

    func signUp(payload: SignUpPayload) {
        isLoading = true
        errorMessage = nil
        onStateChange?(.loadingChanged(true))
        onStateChange?(.error(nil))

        authService.signUp(payload) { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                self.isLoading = false
                self.onStateChange?(.loadingChanged(false))
                
                switch result {
                case .success:
                    self.isSuccess = true
                    self.onStateChange?(.success)
                case .failure(let error):
                    self.errorMessage = error.localizedDescription
                    self.onStateChange?(.error(self.errorMessage))
                }
            }
        }
    }

}
