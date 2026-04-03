import UIKit
import SnapKit

final class CollectionsViewController: UIViewController {
    private let storage: CollectionsStorageProtocol = CollectionsStorage.shared
    private var collections: [UserCollection] = []

    private let tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .plain)
        tv.backgroundColor = .clear
        tv.separatorStyle = .none
        return tv
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(named: "Background")
        title = "Коллекции"
        setupUI()
        reload()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reload()
    }
}

private extension CollectionsViewController {
    func setupUI() {
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .add,
            target: self,
            action: #selector(addTapped)
        )
        navigationItem.rightBarButtonItem?.tintColor = .accent

        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(CollectionCell.self, forCellReuseIdentifier: CollectionCell.identifier)
    }

    func reload() {
        collections = storage.loadCollections()
        tableView.reloadData()
    }

    @objc func addTapped() {
        let vc = EditCollectionViewController(mode: .create) { [weak self] _ in
            self?.reload()
        }
        navigationController?.pushViewController(vc, animated: true)
    }
}

extension CollectionsViewController: UITableViewDataSource, UITableViewDelegate {
    func numberOfSections(in tableView: UITableView) -> Int { 2 }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        section == 0 ? 1 : collections.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: CollectionCell.identifier, for: indexPath) as! CollectionCell
        if indexPath.section == 0 {
            cell.configure(title: "Избранное", iconName: "heart")
        } else {
            let item = collections[indexPath.row]
            cell.configure(title: item.name, iconName: item.iconName)
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section == 0 {
            let favorites = UserCollection(id: UUID(), name: "Избранное", iconName: "heart", movies: [])
            let vc = CollectionDetailsViewController(collection: favorites, isFavorites: true)
            navigationController?.pushViewController(vc, animated: true)
        } else {
            let item = collections[indexPath.row]
            let vc = CollectionDetailsViewController(collection: item)
            navigationController?.pushViewController(vc, animated: true)
        }
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat { 64 }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat { 8 }
}


