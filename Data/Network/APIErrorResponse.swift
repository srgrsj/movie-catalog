import Foundation

struct APIErrorResponse: Decodable {
    let message: String?
    let errors: [String: APIErrorDetail]?

    var firstErrorMessage: String? {
        if let detailed = errors?.values.first,
           let firstMsg = detailed.errors?.first?.errorMessage {
            return firstMsg
        }
        return message
    }
}

struct APIErrorDetail: Decodable {
    let rawValue: String?
    let attemptedValue: String?
    let errors: [APIErrorMessage]?
    let validationState: Int?
    let isContainerNode: Bool?
    let children: [String: APIErrorDetail]?
}

struct APIErrorMessage: Decodable {
    let exception: String?
    let errorMessage: String?
}
