import UIKit
import SwiftUI
import SnapKit
import Kingfisher
 

final class MainViewController: UIViewController {
    private let mainView = MainView()
    private let viewModel: MainViewModel
    private var hasAppearedOnce = false

    init(viewModel: MainViewModel = .init()) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        self.viewModel = .init()
        super.init(coder: coder)
    }
    
    override func loadView() {
        view = mainView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupBindings()
        updateFavoritesVisibility()
        viewModel.refresh()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if hasAppearedOnce {
            viewModel.loadFavorites()
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        hasAppearedOnce = true
    }
}


private extension MainViewController {
    func setupUI() {
        mainView.scrollView.delegate = self
        mainView.favoritesCollectionView.dataSource = self
        mainView.favoritesCollectionView.delegate = self
        mainView.favoritesCollectionView.register(FavoriteMovieCell.self, forCellWithReuseIdentifier: FavoriteMovieCell.identifier)
        mainView.galleryTableView.dataSource = self
        mainView.galleryTableView.delegate = self
        mainView.galleryTableView.register(GalleryMovieCell.self, forCellReuseIdentifier: GalleryMovieCell.identifier)
        mainView.watchButton.addTarget(self, action: #selector(watchButtonTapped), for: .touchUpInside)
    }

    func setupBindings() {
        viewModel.setStateChangeHandler { [weak self] change in
            DispatchQueue.main.async {
                guard let self else { return }
                self.handleStateChange(change)
            }
        }
    }
    
    func handleStateChange(_ change: MainViewModel.StateChange) {
        switch change {
        case .favoritesUpdated:
            mainView.favoritesCollectionView.reloadData()
            updateFavoritesVisibility()
            updateLayoutAndCheckLoadMore()
            
        case .moviesUpdated:
            mainView.galleryTableView.reloadData()
            updateGalleryTableHeight()
            updateLayoutAndCheckLoadMore()
            
        case .promotedMovieUpdated(let movie):
            updatePromotedMovie(movie)
            
        case .loadingFavoritesChanged, .loadingMoviesChanged, .hasMoreMoviesChanged:
            break
            
        case .error(let message):
            if let message = message {
                showAlert(title: "Ошибка", message: message)
            }
        }
    }
    
    func updateFavoritesVisibility() {
        let isEmpty = viewModel.currentFavorites.isEmpty
        
        if isEmpty {
            mainView.favoritesTitleLabelTop?.update(offset: 0)
            mainView.favoritesTitleLabelHeight?.update(offset: 0)
            mainView.favoritesCollectionViewTop?.update(offset: 0)
            mainView.favoritesCollectionViewHeight?.update(offset: 0)
            mainView.galleryTitleLabelTopFromFavorites?.update(priority: .init(1))
            mainView.favoritesTitleLabel.isHidden = true
            mainView.favoritesCollectionView.isHidden = true
        } else {
            mainView.favoritesTitleLabelTop?.update(offset: 24)
            mainView.favoritesTitleLabelHeight?.update(offset: 30)
            mainView.favoritesCollectionViewTop?.update(offset: 12)
            mainView.favoritesCollectionViewHeight?.update(offset: 144)
            mainView.galleryTitleLabelTopFromFavorites?.update(priority: .high)
            mainView.galleryTitleLabelTopFromFavorites?.update(offset: 24)
            mainView.favoritesTitleLabel.isHidden = false
            mainView.favoritesCollectionView.isHidden = false
        }
    }
    
    func updateGalleryTableHeight() {
        mainView.galleryTableView.layoutIfNeeded()
        let height = mainView.galleryTableView.contentSize.height
        mainView.galleryTableHeight?.update(offset: height)
    }
    
    func updatePromotedMovie(_ movie: MovieElementModel?) {
        guard let poster = movie?.poster, let url = URL(string: poster) else { return }
        let targetSize = CGSize(width: 360, height: 320)
        let processor = ResizingImageProcessor(referenceSize: targetSize, mode: .aspectFill)
        mainView.bannerImageView.kf.setImage(
            with: url,
            options: [
                .processor(processor),
                .transition(.fade(0.25)),
                .cacheOriginalImage
            ]
        )
    }
    
    func updateLayoutAndCheckLoadMore() {
        mainView.setNeedsLayout()
        mainView.layoutIfNeeded()
        mainView.scrollView.layoutIfNeeded()
        checkAndLoadMoreIfNeeded()
    }
}


extension MainViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        viewModel.currentFavorites.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: FavoriteMovieCell.identifier,
            for: indexPath
        ) as! FavoriteMovieCell
        let movie = viewModel.currentFavorites[indexPath.item]
        cell.configure(with: movie.poster) { [weak self] in
            self?.viewModel.removeFavorite(id: movie.id)
        }
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        CGSize(width: 100, height: 144)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let movie = viewModel.currentFavorites[indexPath.item]
        let vm = MovieViewModel(movieId: movie.id)
        let vc = UIHostingController(rootView:
            MovieView(viewModel: vm)
                .navigationBarBackButtonHidden(true)
                .navigationBarHidden(true)
        )
        navigationController?.pushViewController(vc, animated: true)
    }
}

extension MainViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.currentMovies.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: GalleryMovieCell.identifier, for: indexPath) as! GalleryMovieCell
        let movie = viewModel.currentMovies[indexPath.row]
        cell.configure(with: movie)
        return cell
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 176
    }
    
    

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let movie = viewModel.currentMovies[indexPath.row]
        let vm = MovieViewModel(movieId: movie.id)
        let vc = UIHostingController(rootView:
            MovieView(viewModel: vm)
                .navigationBarBackButtonHidden(true)
                .navigationBarHidden(true)
        )
        navigationController?.pushViewController(vc, animated: true)
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        guard scrollView === mainView.scrollView else { return }
        checkAndLoadMoreIfNeeded()
    }
    
    private func checkAndLoadMoreIfNeeded() {
        let offsetY = mainView.scrollView.contentOffset.y
        let contentHeight = mainView.scrollView.contentSize.height
        let height = mainView.scrollView.bounds.size.height
        
        if contentHeight > 0 && offsetY + height * 1.5 >= contentHeight {
            viewModel.loadNextMoviesPage()
        }
    }
}

private extension MainViewController {
    @objc func watchButtonTapped() {
        guard let promotedMovie = viewModel.currentPromotedMovie else { return }
        let vm = MovieViewModel(movieId: promotedMovie.id)
        let vc = UIHostingController(rootView:
            MovieView(viewModel: vm)
                .navigationBarBackButtonHidden(true)
                .navigationBarHidden(true)
        )
        navigationController?.pushViewController(vc, animated: true)
    }
}

private extension MainViewController {
    func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
