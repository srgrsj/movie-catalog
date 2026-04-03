import Foundation

struct GenreUIModel {
    let id: UUID
    let name: String
}

struct UserShortUIModel {
    let userId: UUID
    let nickName: String
    let avatar: String
}

struct ReviewUIModel {
    let id: UUID
    let rating: Int
    let reviewText: String
    let isAnonymous: Bool
    let createDateTime: Date
    let author: UserShortUIModel
}

struct MovieDetailsUIModel {
    let id: UUID
    let name: String
    let poster: String
    let year: Int
    let country: String
    let genres: [GenreUIModel]
    let reviews: [ReviewUIModel]
    let time: Int
    let tagline: String
    let description: String
    let director: String
    let budget: Int
    let fees: Int
    let ageLimit: Int
}

extension MovieDetailsUIModel {
    init(from api: MovieDetailsModel) {
        self.id = api.id
        self.name = api.name ?? ""
        self.poster = api.poster ?? ""
        self.year = api.year
        self.country = api.country ?? ""
        self.genres = (api.genres ?? []).map { GenreUIModel(id: $0.id, name: $0.name ?? "") }
        self.reviews = (api.reviews ?? []).map { review in
            let author = UserShortUIModel(
                userId: review.author.userId,
                nickName: review.author.nickName ?? "",
                avatar: review.author.avatar ?? ""
            )
            return ReviewUIModel(
                id: review.id,
                rating: review.rating,
                reviewText: review.reviewText ?? "",
                isAnonymous: review.isAnonymous,
                createDateTime: review.createDateTime,
                author: author
            )
        }
        self.time = api.time
        self.tagline = api.tagline ?? ""
        self.description = api.description ?? ""
        self.director = api.director ?? ""
        self.budget = api.budget ?? 0
        self.fees = api.fees ?? 0
        self.ageLimit = api.ageLimit
    }
}


