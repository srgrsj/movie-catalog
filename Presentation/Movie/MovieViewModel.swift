import Foundation
import Combine

final class MovieViewModel : ObservableObject {
    private let movieId: UUID
    private let moviesService: MoviesServicing
    private let favoriteService: FavoritesServicing
    private let reviewsService: ReviewsServicing
    private let profileService: ProfileServicing = DefaultProfileService()
    private let tokenStorage: TokenStorage
    private let collectionsStorage: CollectionsStorageProtocol = CollectionsStorage.shared
    var onAppear: (() -> Void)?
    var onDisappear: (() -> Void)?
    @Published var movie: MovieDetailsUIModel?
    @Published private(set) var isFavorite = false
    @Published private(set) var isFavoriteUpdating = false
    @Published private(set) var collections: [UserCollection] = []
    @Published private(set) var currentUserId: UUID?

    init(movieId: UUID,
         onAppear: (() -> Void)? = nil,
         onDisappear: (() -> Void)? = nil,
         moviesService: MoviesServicing = DefaultMoviesService(),
         favoriteService: FavoritesServicing = DefaultFavoritesService(),
         reviewsService: ReviewsServicing = DefaultReviewsService(),
         tokenStorage: TokenStorage = KeychainTokenStorage()) {
        self.movieId = movieId
        self.onAppear = onAppear
        self.onDisappear = onDisappear
        self.moviesService = moviesService
        self.favoriteService = favoriteService
        self.reviewsService = reviewsService
        self.tokenStorage = tokenStorage
        getMovieDetails()
        loadFavoriteState()
        reloadCollections()
        loadCurrentUserIfAuthorized()
    }
    
    let exampleMovie = MovieDetailsUIModel(
        id: UUID(uuidString: "819ff720-1dc0-4d32-a2ad-08d9b9f3d2a2") ?? UUID(),
        name: "",
        poster: "",
        year: 123,
        country: "",
        genres: [],
        reviews: [],
        time: 148,
        tagline: "",
        description: "",
        director: "",
        budget: 123,
        fees: 123,
        ageLimit: 123
    )
    
    func getMovieDetails() {
        moviesService.getMovieDetails(id: movieId) { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                switch result {
                case .success(let details):
                    self.movie = MovieDetailsUIModel(from: details)
                case .failure:
                    break
                }
            }
        }
    }
    
    func changeFavoriteState() {
        guard !isFavoriteUpdating else { return }
        isFavoriteUpdating = true

        let targetId = movie?.id ?? movieId
        let completion: (Result<Void, NetworkError>) -> Void = { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                self.isFavoriteUpdating = false
                switch result {
                case .success:
                    self.isFavorite.toggle()
                case .failure:
                    break
                }
            }
        }

        if isFavorite {
            favoriteService.removeFromFavorites(id: targetId, completion: completion)
        } else {
            favoriteService.addToFavorites(id: targetId, completion: completion)
        }
    }

    private func loadFavoriteState() {
        favoriteService.getFavorites { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                switch result {
                case .success(let model):
                    let isFavorite = model.movies?.contains(where: { $0.id == self.movieId }) ?? false
                    self.isFavorite = isFavorite
                case .failure:
                    break
                }
            }
        }
    }

    func reloadCollections() {
        collections = collectionsStorage.loadCollections()
    }

    func addCurrentMovie(to collectionId: UUID) {
        guard let details = movie else { return }
        let item = CollectionMovie(
            id: details.id,
            title: details.name,
            poster: details.poster,
            overview: details.description
        )
        collectionsStorage.addMovie(item, to: collectionId)
        reloadCollections()
    }

    func addReview(text: String, rating: Int, isAnonymous: Bool, completion: (() -> Void)? = nil) {
        let payload = ReviewModifyModel(reviewText: text, rating: rating, isAnonymous: isAnonymous)
        reviewsService.add(movieId: movie?.id ?? movieId, payload: payload) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success:
                    self?.getMovieDetails()
                    completion?()
                case .failure:
                    completion?()
                }
            }
        }
    }

    func editReview(id: UUID, text: String, rating: Int, isAnonymous: Bool, completion: (() -> Void)? = nil) {
        let payload = ReviewModifyModel(reviewText: text, rating: rating, isAnonymous: isAnonymous)
        reviewsService.edit(movieId: movie?.id ?? movieId, id: id, payload: payload) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success:
                    self?.getMovieDetails()
                    completion?()
                case .failure:
                    completion?()
                }
            }
        }
    }

    func deleteReview(id: UUID, completion: (() -> Void)? = nil) {
        reviewsService.delete(movieId: movie?.id ?? movieId, id: id) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success:
                    self?.getMovieDetails()
                    completion?()
                case .failure:
                    completion?()
                }
            }
        }
    }

    func isAuthorized() -> Bool {
        tokenStorage.readToken() != nil
    }

    private func loadCurrentUserIfAuthorized() {
        guard isAuthorized() else { return }
        profileService.getProfile { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                if case let .success(profile) = result {
                    self.currentUserId = profile.id
                }
            }
        }
    }
}

