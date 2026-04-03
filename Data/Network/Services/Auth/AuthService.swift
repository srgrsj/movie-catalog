import Foundation
import Alamofire

protocol AuthServicing {
    func signUp(_ payload: SignUpPayload, completion: @escaping (Result<Void, NetworkError>) -> Void)
    func signIn(_ payload: SignInPayload, completion: @escaping (Result<Void, NetworkError>) -> Void)
    func logout(completion: @escaping (Result<Void, NetworkError>) -> Void)
}

final class DefaultAuthService: AuthServicing {
    private let apiClient: APIClient
    private let tokenStorage: TokenStorage

    convenience init() {
        let storage = KeychainTokenStorage()
        let client = AlamofireAPIClient(tokenProvider: storage.readToken)
        self.init(apiClient: client, tokenStorage: storage)
    }

    init(apiClient: APIClient = AlamofireAPIClient(),
         tokenStorage: TokenStorage = KeychainTokenStorage()) {
        self.apiClient = apiClient
        self.tokenStorage = tokenStorage
    }

    func signUp(_ payload: SignUpPayload, completion: @escaping (Result<Void, NetworkError>) -> Void) {
        apiClient.request(
            Endpoints.register,
            method: .post,
            parameters: payload,
            headers: nil
        ) { (result: Result<SignUpResponse, NetworkError>) in
            switch result {
            case .success(let response):
                do {
                    try self.tokenStorage.save(token: response.token)
                    completion(.success(()))
                } catch {
                    completion(.failure(.unknown))
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }

    func signIn(_ payload: SignInPayload, completion: @escaping (Result<Void, NetworkError>) -> Void) {
        apiClient.request(
            Endpoints.login,
            method: .post,
            parameters: payload,
            headers: nil
        ) { (result: Result<SignInResponse, NetworkError>) in
            switch result {
            case .success(let response):
                do {
                    try self.tokenStorage.save(token: response.token)
                    completion(.success(()))
                } catch {
                    completion(.failure(.unknown))
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    func logout(completion: @escaping (Result<Void, NetworkError>) -> Void) {
        apiClient.request(
            Endpoints.logout,
            method: .post,
            parameters: Optional<Int>.none as Int?,
            headers: nil
        ) { (result: Result<EmptyResponse, NetworkError>) in
            switch result {
            case .success:
                do {
                    try self.tokenStorage.deleteToken()
                } catch {
                }
                completion(.success(()))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}

struct EmptyResponse: Decodable {
}


struct SignUpResponse: Decodable {
    let token: String
}

struct SignInResponse: Decodable {
    let token: String
}
