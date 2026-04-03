import Foundation

struct SignUpPayload: Encodable {
    let userName: String
    let name: String
    let password: String
    let email: String
    let birthDate: Date
    let gender: Int
}
