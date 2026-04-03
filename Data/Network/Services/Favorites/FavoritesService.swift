import Foundation
import Alamofire

protocol FavoritesServicing {
    func getFavorites(completion: @escaping (Result<MoviesListModel, NetworkError>) -> Void)
    func addToFavorites(id: UUID, completion: @escaping (Result<Void, NetworkError>) -> Void)
    func removeFromFavorites(id: UUID, completion: @escaping (Result<Void, NetworkError>) -> Void)
}

final class DefaultFavoritesService: FavoritesServicing {
    private let apiClient: APIClient

    convenience init() {
        let storage = KeychainTokenStorage()
        let client = AlamofireAPIClient(tokenProvider: storage.readToken)
        self.init(apiClient: client)
    }

    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }

    func getFavorites(completion: @escaping (Result<MoviesListModel, NetworkError>) -> Void) {
        apiClient.request(
            Endpoints.favorites,
            method: .get,
            parameters: Optional<Int>.none as Int?,
            headers: nil,
            completion: completion
        )
    }

    func addToFavorites(id: UUID, completion: @escaping (Result<Void, NetworkError>) -> Void) {
        apiClient.request(
            Endpoints.favoritesAdd(id),
            method: .post,
            parameters: Optional<Int>.none as Int?,
            headers: nil
        ) { (result: Result<EmptyResponse, NetworkError>) in
            switch result {
            case .success: completion(.success(()))
            case .failure(let error): completion(.failure(error))
            }
        }
    }

    func removeFromFavorites(id: UUID, completion: @escaping (Result<Void, NetworkError>) -> Void) {
        apiClient.request(
            Endpoints.favoritesDelete(id),
            method: .delete,
            parameters: Optional<Int>.none as Int?,
            headers: nil
        ) { (result: Result<EmptyResponse, NetworkError>) in
            switch result {
            case .success: completion(.success(()))
            case .failure(let error): completion(.failure(error))
            }
        }
    }
}
