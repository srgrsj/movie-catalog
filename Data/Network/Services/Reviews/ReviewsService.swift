import Foundation
import Alamofire

protocol ReviewsServicing {
    func add(movieId: UUID, payload: ReviewModifyModel, completion: @escaping (Result<Void, NetworkError>) -> Void)
    func edit(movieId: UUID, id: UUID, payload: ReviewModifyModel, completion: @escaping (Result<Void, NetworkError>) -> Void)
    func delete(movieId: UUID, id: UUID, completion: @escaping (Result<Void, NetworkError>) -> Void)
}

final class DefaultReviewsService: ReviewsServicing {
    private let apiClient: APIClient

    convenience init() {
        let storage = KeychainTokenStorage()
        let client = AlamofireAPIClient(tokenProvider: storage.readToken)
        self.init(apiClient: client)
    }

    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }

    func add(movieId: UUID, payload: ReviewModifyModel, completion: @escaping (Result<Void, NetworkError>) -> Void) {
        apiClient.request(
            Endpoints.reviewAdd(movieId: movieId),
            method: .post,
            parameters: payload,
            headers: nil
        ) { (result: Result<EmptyResponse, NetworkError>) in
            switch result {
            case .success: completion(.success(()))
            case .failure(let error): completion(.failure(error))
            }
        }
    }

    func edit(movieId: UUID, id: UUID, payload: ReviewModifyModel, completion: @escaping (Result<Void, NetworkError>) -> Void) {
        apiClient.request(
            Endpoints.reviewEdit(movieId: movieId, id: id),
            method: .put,
            parameters: payload,
            headers: nil
        ) { (result: Result<EmptyResponse, NetworkError>) in
            switch result {
            case .success: completion(.success(()))
            case .failure(let error): completion(.failure(error))
            }
        }
    }

    func delete(movieId: UUID, id: UUID, completion: @escaping (Result<Void, NetworkError>) -> Void) {
        apiClient.request(
            Endpoints.reviewDelete(movieId: movieId, id: id),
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
