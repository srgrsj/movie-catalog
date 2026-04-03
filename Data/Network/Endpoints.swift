import Foundation

enum API {
    static let baseURL = URL(string: "https://react-midterm.kreosoft.space/api")!
}

enum Endpoints {
    static var register: URL { API.baseURL.appendingPathComponent("account/register") }
    static var login: URL { API.baseURL.appendingPathComponent("account/login") }
    static var logout: URL { API.baseURL.appendingPathComponent("account/logout") }

    static var favorites: URL { API.baseURL.appendingPathComponent("favorites") }
    static func favoritesAdd(_ id: UUID) -> URL {
        API.baseURL.appendingPathComponent("favorites").appendingPathComponent(id.uuidString).appendingPathComponent("add")
    }
    static func favoritesDelete(_ id: UUID) -> URL {
        API.baseURL.appendingPathComponent("favorites").appendingPathComponent(id.uuidString).appendingPathComponent("delete")
    }

    static func movies(_ page: Int) -> URL {
        API.baseURL.appendingPathComponent("movies").appendingPathComponent(String(page))
    }
    static func movieDetails(_ id: UUID) -> URL {
        API.baseURL.appendingPathComponent("movies").appendingPathComponent("details").appendingPathComponent(id.uuidString)
    }

    static func reviewAdd(movieId: UUID) -> URL {
        API.baseURL.appendingPathComponent("movie").appendingPathComponent(movieId.uuidString).appendingPathComponent("review").appendingPathComponent("add")
    }
    static func reviewEdit(movieId: UUID, id: UUID) -> URL {
        API.baseURL.appendingPathComponent("movie").appendingPathComponent(movieId.uuidString).appendingPathComponent("review").appendingPathComponent(id.uuidString).appendingPathComponent("edit")
    }
    static func reviewDelete(movieId: UUID, id: UUID) -> URL {
        API.baseURL.appendingPathComponent("movie").appendingPathComponent(movieId.uuidString).appendingPathComponent("review").appendingPathComponent(id.uuidString).appendingPathComponent("delete")
    }

    static var profile: URL { API.baseURL.appendingPathComponent("account/profile") }
}
