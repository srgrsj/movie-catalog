import Foundation

enum MainState {
    case idle
    case loadingFavorites
    case loadingMovies
    case loaded(
        favorites: [MovieElementModel],
        movies: [MovieElementModel],
        promotedMovie: MovieElementModel?,
        hasMoreMovies: Bool
    )
    case error(String)
}

final class MainViewModel {
    enum StateChange {
        case favoritesUpdated([MovieElementModel])
        case moviesUpdated([MovieElementModel])
        case promotedMovieUpdated(MovieElementModel?)
        case loadingFavoritesChanged(Bool)
        case loadingMoviesChanged(Bool)
        case error(String?)
        case hasMoreMoviesChanged(Bool)
    }

    private var favorites: [MovieElementModel] = []
    private var movies: [MovieElementModel] = []
    private var promotedMovie: MovieElementModel?
    private var isLoadingFavorites = false
    private var isLoadingMovies = false
    private var hasMoreMovies = true
    private var errorMessage: String?
    private var currentPage = 1

    private var onStateChange: ((StateChange) -> Void)?

    private let moviesService: MoviesServicing
    private let favoritesService: FavoritesServicing

    init(
        moviesService: MoviesServicing = DefaultMoviesService(),
        favoritesService: FavoritesServicing = DefaultFavoritesService()
    ) {
        self.moviesService = moviesService
        self.favoritesService = favoritesService
    }

    func setStateChangeHandler(_ handler: @escaping (StateChange) -> Void) {
        onStateChange = handler
    }

    var currentFavorites: [MovieElementModel] {
        return favorites
    }

    var currentMovies: [MovieElementModel] {
        return movies
    }

    var currentPromotedMovie: MovieElementModel? {
        return promotedMovie
    }

    var currentIsLoadingFavorites: Bool {
        return isLoadingFavorites
    }

    var currentIsLoadingMovies: Bool {
        return isLoadingMovies
    }

    var currentHasMoreMovies: Bool {
        return hasMoreMovies
    }

    var currentErrorMessage: String? {
        return errorMessage
    }

    func refresh() {
        errorMessage = nil
        onStateChange?(.error(nil))
        loadFavorites()
        resetAndLoadMovies()
    }

    func loadFavorites() {
        isLoadingFavorites = true
        errorMessage = nil
        onStateChange?(.loadingFavoritesChanged(true))
        onStateChange?(.error(nil))
        
        favoritesService.getFavorites { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                self.isLoadingFavorites = false
                self.onStateChange?(.loadingFavoritesChanged(false))
                
                switch result {
                case .success(let model):
                    self.favorites = model.movies ?? []
                    self.onStateChange?(.favoritesUpdated(self.favorites))
                case .failure(let error):
                    self.errorMessage = error.localizedDescription
                    self.onStateChange?(.error(self.errorMessage))
                }
            }
        }
    }

    func resetAndLoadMovies() {
        movies.removeAll()
        currentPage = 1
        hasMoreMovies = true
        promotedMovie = nil
        onStateChange?(.moviesUpdated(movies))
        onStateChange?(.promotedMovieUpdated(nil))
        onStateChange?(.hasMoreMoviesChanged(true))
        loadNextMoviesPage()
    }

    func loadNextMoviesPage() {
        guard !isLoadingMovies, hasMoreMovies else { return }
        isLoadingMovies = true
        errorMessage = nil
        onStateChange?(.loadingMoviesChanged(true))
        onStateChange?(.error(nil))

        moviesService.getMovies(page: currentPage) { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                self.isLoadingMovies = false
                self.onStateChange?(.loadingMoviesChanged(false))
                
                switch result {
                case .success(let paged):
                    var newMovies = paged.movies ?? []

                    if self.currentPage == 1 && self.promotedMovie == nil {
                        self.promotedMovie = newMovies.first
                        if !newMovies.isEmpty { newMovies.removeFirst() }
                        self.onStateChange?(.promotedMovieUpdated(self.promotedMovie))
                    }

                    self.movies.append(contentsOf: newMovies)
                    self.onStateChange?(.moviesUpdated(self.movies))

                    let pageInfo = paged.pageInfo
                    self.hasMoreMovies = pageInfo.currentPage < pageInfo.pageCount
                    self.onStateChange?(.hasMoreMoviesChanged(self.hasMoreMovies))
                    
                    if self.hasMoreMovies {
                        self.currentPage += 1
                    }
                case .failure(let error):
                    self.errorMessage = error.localizedDescription
                    self.onStateChange?(.error(self.errorMessage))
                }
            }
        }
    }

    func removeFavorite(id: UUID) {
        errorMessage = nil
        onStateChange?(.error(nil))
        favoritesService.removeFromFavorites(id: id) { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                switch result {
                case .success:
                    if let index = self.favorites.firstIndex(where: { $0.id == id }) {
                        self.favorites.remove(at: index)
                        self.onStateChange?(.favoritesUpdated(self.favorites))
                    }
                case .failure(let error):
                    self.errorMessage = error.localizedDescription
                    self.onStateChange?(.error(self.errorMessage))
                }
            }
        }
    }
}
