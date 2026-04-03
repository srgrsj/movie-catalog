import Foundation
import Alamofire

protocol ProfileServicing {
    func getProfile(completion: @escaping (Result<ProfileModel, NetworkError>) -> Void)
    func updateProfile(_ profile: ProfileModel, completion: @escaping (Result<Void, NetworkError>) -> Void)
}

final class DefaultProfileService: ProfileServicing {
    private let apiClient: APIClient

    init(apiClient: APIClient = AlamofireAPIClient(tokenProvider: KeychainTokenStorage().readToken)) {
        self.apiClient = apiClient
    }

    func getProfile(completion: @escaping (Result<ProfileModel, NetworkError>) -> Void) {
        apiClient.request(
            Endpoints.profile,
            method: .get,
            parameters: Optional<Int>.none as Int?,
            headers: nil,
            completion: completion
        )
    }

    func updateProfile(_ profile: ProfileModel, completion: @escaping (Result<Void, NetworkError>) -> Void) {
        apiClient.request(
            Endpoints.profile,
            method: .put,
            parameters: profile,
            headers: nil
        ) { (result: Result<EmptyResponse, NetworkError>) in
            switch result {
            case .success: completion(.success(()))
            case .failure(let error): completion(.failure(error))
            }
        }
    }
}
