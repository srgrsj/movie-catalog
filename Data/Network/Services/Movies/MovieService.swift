import Foundation
import Alamofire

protocol MoviesServicing {
    func getMovies(page: Int, completion: @escaping (Result<MoviesPagedListModel, NetworkError>) -> Void)
    func getMovieDetails(id: UUID, completion: @escaping (Result<MovieDetailsModel, NetworkError>) -> Void)
}

final class DefaultMoviesService: MoviesServicing {
    private let apiClient: APIClient

    init(apiClient: APIClient = AlamofireAPIClient()) {
        self.apiClient = apiClient
    }

    func getMovies(page: Int, completion: @escaping (Result<MoviesPagedListModel, NetworkError>) -> Void) {
        apiClient.request(
            Endpoints.movies(page),
            method: .get,
            parameters: Optional<Int>.none as Int?,
            headers: nil,
            completion: completion
        )
    }

    func getMovieDetails(id: UUID, completion: @escaping (Result<MovieDetailsModel, NetworkError>) -> Void) {
        apiClient.request(
            Endpoints.movieDetails(id),
            method: .get,
            parameters: Optional<Int>.none as Int?,
            headers: nil,
            completion: completion
        )
    }
}
