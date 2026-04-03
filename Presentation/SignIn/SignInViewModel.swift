import Foundation

enum SignInState {
    case idle
    case loading
    case success
    case error(String)
}

final class SignInViewModel {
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

    func signIn(login: String, password: String) {
        guard !login.isEmpty, !password.isEmpty else {
            errorMessage = "Введите логин и пароль"
            onStateChange?(.error(errorMessage))
            return
        }

        if password.count < 6 {
            errorMessage = "Пароль должен содержать минимум 6 символов"
            onStateChange?(.error(errorMessage))
            return
        }

        isLoading = true
        errorMessage = nil
        onStateChange?(.loadingChanged(true))
        onStateChange?(.error(nil))

        let payload = SignInPayload(userName: login, password: password)

        authService.signIn(payload) { [weak self] result in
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
