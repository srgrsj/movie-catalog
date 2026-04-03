import Foundation

struct CollectionMovie: Codable, Equatable, Identifiable {
    let id: UUID
    var title: String
    var poster: String
    var overview: String
}

struct UserCollection: Codable, Equatable, Identifiable {
    let id: UUID
    var name: String
    var iconName: String
    var movies: [CollectionMovie]
}

protocol CollectionsStorageProtocol {
    func loadCollections() -> [UserCollection]
    func saveCollection(_ collection: UserCollection)
    func updateCollection(_ collection: UserCollection)
    func deleteCollection(id: UUID)
    func addMovie(_ movie: CollectionMovie, to collectionId: UUID)
    func removeMovie(_ movieId: UUID, from collectionId: UUID)
}

final class CollectionsStorage: CollectionsStorageProtocol {
    static let shared = CollectionsStorage()

    private let defaults: UserDefaults
    private let collectionsKey = "collections_storage_key"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        bootstrapIfNeeded()
    }

    func loadCollections() -> [UserCollection] {
        guard let data = defaults.data(forKey: collectionsKey) else { return [] }
        do {
            let items = try JSONDecoder().decode([UserCollection].self, from: data)
            return items
        } catch {
            return []
        }
    }

    func saveCollection(_ collection: UserCollection) {
        var all = loadCollections()
        all.append(collection)
        persist(all)
    }

    func updateCollection(_ collection: UserCollection) {
        var all = loadCollections()
        if let idx = all.firstIndex(where: { $0.id == collection.id }) {
            all[idx] = collection
            persist(all)
        }
    }

    func deleteCollection(id: UUID) {
        var all = loadCollections()
        all.removeAll { $0.id == id }
        persist(all)
    }

    func addMovie(_ movie: CollectionMovie, to collectionId: UUID) {
        var all = loadCollections()
        guard let idx = all.firstIndex(where: { $0.id == collectionId }) else { return }
        if all[idx].movies.contains(where: { $0.id == movie.id }) == false {
            all[idx].movies.append(movie)
            persist(all)
        }
    }

    func removeMovie(_ movieId: UUID, from collectionId: UUID) {
        var all = loadCollections()
        guard let idx = all.firstIndex(where: { $0.id == collectionId }) else { return }
        all[idx].movies.removeAll { $0.id == movieId }
        persist(all)
    }

    private func persist(_ collections: [UserCollection]) {
        do {
            let data = try JSONEncoder().encode(collections)
            defaults.set(data, forKey: collectionsKey)
        } catch {
        }
    }

    private func bootstrapIfNeeded() {
        if defaults.data(forKey: collectionsKey) == nil {
            persist([])
        }
    }
}
