import UIKit
import SwiftUI
import SnapKit

final class CollectionDetailsViewController: UIViewController {
    private let collection: UserCollection
    private let storage: CollectionsStorageProtocol
    private let favoritesService: FavoritesServicing
    private let moviesService: MoviesServicing
    private let isFavorites: Bool

    private var movies: [CollectionMovie]

    private let tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .plain)
        tv.backgroundColor = .clear
        tv.separatorStyle = .none
        return tv
    }()

    init(
        collection: UserCollection,
        storage: CollectionsStorageProtocol = CollectionsStorage.shared,
        favoritesService: FavoritesServicing = DefaultFavoritesService(),
        moviesService: MoviesServicing = DefaultMoviesService(),
        isFavorites: Bool = false
    ) {
        self.collection = collection
        self.storage = storage
        self.favoritesService = favoritesService
        self.moviesService = moviesService
        self.isFavorites = isFavorites
        self.movies = collection.movies
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(named: "Background")
        title = collection.name

        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(CollectionMovieCell.self, forCellReuseIdentifier: CollectionMovieCell.identifier)

        if !isFavorites {
            navigationItem.rightBarButtonItem = UIBarButtonItem(
                image: UIImage(systemName: "pencil"),
                style: .plain,
                target: self,
                action: #selector(editTapped)
            )
            navigationItem.rightBarButtonItem?.tintColor = .accent
        }

        if isFavorites { loadFavorites() }
    }
}

extension CollectionDetailsViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        movies.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: CollectionMovieCell.identifier, for: indexPath) as! CollectionMovieCell
        let m = movies[indexPath.row]
        cell.configure(m)
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let m = movies[indexPath.row]
        let vm = MovieViewModel(movieId: m.id)
        let vc = UIHostingController(rootView:
            MovieView(viewModel: vm)
                .navigationBarBackButtonHidden(true)
                .navigationBarHidden(true)
        )
        navigationController?.pushViewController(vc, animated: true)
    }


    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let delete = UIContextualAction(style: .destructive, title: "Удалить") { [weak self] _, _, done in
            guard let self else { return }
            let movie = self.movies[indexPath.row]
            if self.isFavorites {
                self.favoritesService.removeFromFavorites(id: movie.id) { [weak self] _ in
                    DispatchQueue.main.async {
                        guard let self else { return }
                        self.movies.remove(at: indexPath.row)
                        tableView.deleteRows(at: [indexPath], with: .automatic)
                        done(true)
                    }
                }
            } else {
                self.movies.remove(at: indexPath.row)
                self.storage.removeMovie(movie.id, from: self.collection.id)
                tableView.deleteRows(at: [indexPath], with: .automatic)
                done(true)
            }
        }
        delete.backgroundColor = .accent
        delete.image = UIImage(systemName: "trash")
        return UISwipeActionsConfiguration(actions: [delete])
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat { 115 }
}

private extension CollectionDetailsViewController {
    func loadFavorites() {
        favoritesService.getFavorites { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                switch result {
                case .success(let model):
                    let baseList = (model.movies ?? []).map { element in
                        CollectionMovie(
                            id: element.id,
                            title: element.name ?? "",
                            poster: element.poster ?? "",
                            overview: ""
                        )
                    }
                    self.movies = baseList
                    self.tableView.reloadData()
                    
                    for (index, item) in self.movies.enumerated() {
                        self.moviesService.getMovieDetails(id: item.id) { [weak self] result in
                            DispatchQueue.main.async {
                                guard let self else { return }
                                switch result {
                                case .success(let details):
                                    if index < self.movies.count && self.movies[index].id == item.id {
                                        self.movies[index].overview = details.description ?? ""
                                        self.tableView.reloadRows(at: [IndexPath(row: index, section: 0)], with: .none)
                                    } else {
                                        if let idx = self.movies.firstIndex(where: { $0.id == item.id }) {
                                            self.movies[idx].overview = details.description ?? ""
                                            self.tableView.reloadRows(at: [IndexPath(row: idx, section: 0)], with: .none)
                                        }
                                    }
                                case .failure:
                                    break
                                }
                            }
                        }
                    }
                case .failure:
                    break
                }
            }
        }
    }
    @objc func editTapped() {
        let vc = EditCollectionViewController(mode: .edit(collection)) { [weak self] updated in
            guard let self else { return }
            self.title = updated.name
            self.movies = updated.movies
            self.tableView.reloadData()
        }
        navigationController?.pushViewController(vc, animated: true)
    }
}
