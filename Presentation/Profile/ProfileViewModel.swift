import Foundation

enum ProfileState {
    case idle
    case loading
    case loaded(ProfileModel)
    case error(String)
    case loggedOut
}

final class ProfileViewModel {
    enum StateChange {
        case loadingChanged(Bool)
        case profileUpdated(ProfileModel?)
        case error(String?)
        case didLogout
    }

    private var isLoading = false
    private var errorMessage: String?
    private var profile: ProfileModel?
    private var didLogout = false

    private var onStateChange: ((StateChange) -> Void)?

    private let profileService: ProfileServicing
    private let authService: AuthServicing

    init(profileService: ProfileServicing = DefaultProfileService(),
         authService: AuthServicing = DefaultAuthService()) {
        self.profileService = profileService
        self.authService = authService
    }

    func setStateChangeHandler(_ handler: @escaping (StateChange) -> Void) {
        onStateChange = handler
    }

    var currentProfile: ProfileModel? {
        return profile
    }

    var currentIsLoading: Bool {
        return isLoading
    }

    var currentErrorMessage: String? {
        return errorMessage
    }

    var currentDidLogout: Bool {
        return didLogout
    }

    func loadProfile() {
        isLoading = true
        errorMessage = nil
        onStateChange?(.loadingChanged(true))
        onStateChange?(.error(nil))
        
        profileService.getProfile { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                self.isLoading = false
                self.onStateChange?(.loadingChanged(false))
                
                switch result {
                case .success(let model):
                    self.profile = model
                    self.onStateChange?(.profileUpdated(model))
                case .failure(let error):
                    self.errorMessage = error.localizedDescription
                    self.onStateChange?(.error(self.errorMessage))
                }
            }
        }
    }

    func logout() {
        isLoading = true
        errorMessage = nil
        onStateChange?(.loadingChanged(true))
        onStateChange?(.error(nil))
        
        authService.logout { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                self.isLoading = false
                self.onStateChange?(.loadingChanged(false))
                
                switch result {
                case .success:
                    self.didLogout = true
                    self.onStateChange?(.didLogout)
                case .failure(let error):
                    self.errorMessage = error.localizedDescription
                    self.onStateChange?(.error(self.errorMessage))
                }
            }
        }
    }

}


