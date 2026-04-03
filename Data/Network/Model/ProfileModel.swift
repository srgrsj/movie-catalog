import Foundation

struct ProfileModel: Codable {
    let id: UUID?
    var nickName: String?
    var email: String
    var avatarLink: String?
    var name: String
    var birthDate: Date
    var gender: Gender
}
