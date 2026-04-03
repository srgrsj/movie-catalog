import Foundation

enum Gender: Int, Codable {
    case female = 0
    case male = 1
}

struct GenreModel: Codable {
    let id: UUID
    let name: String?
}

struct ReviewShortModel: Codable {
    let id: UUID
    let rating: Int
}

struct MovieElementModel: Codable {
    let id: UUID
    let name: String?
    let poster: String?
    let year: Int
    let country: String?
    let genres: [GenreModel]?
    let reviews: [ReviewShortModel]?
}

struct MoviesListModel: Codable {
    let movies: [MovieElementModel]?
}

struct PageInfoModel: Codable {
    let pageSize: Int
    let pageCount: Int
    let currentPage: Int
}

struct MoviesPagedListModel: Codable {
    let movies: [MovieElementModel]?
    let pageInfo: PageInfoModel
}

struct UserShortModel: Codable {
    let userId: UUID
    let nickName: String?
    let avatar: String?
}

struct ReviewModel: Codable {
    let id: UUID
    let rating: Int
    let reviewText: String?
    let isAnonymous: Bool
    let createDateTime: Date
    let author: UserShortModel
}

struct MovieDetailsModel: Codable {
    let id: UUID
    let name: String?
    let poster: String?
    let year: Int
    let country: String?
    let genres: [GenreModel]?
    let reviews: [ReviewModel]?
    let time: Int
    let tagline: String?
    let description: String?
    let director: String?
    let budget: Int?
    let fees: Int?
    let ageLimit: Int
}


struct ReviewModifyModel: Encodable {
    let reviewText: String
    let rating: Int?
    let isAnonymous: Bool?
}
