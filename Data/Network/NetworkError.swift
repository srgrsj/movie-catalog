import Foundation

enum NetworkError: Error {
    case network(String)
    case server(message: String)
    case decoding
    case unknown

    var localizedDescription: String {
        switch self {
        case .network(let message):
            return message
        case .server(let message):
            return message
        case .decoding:
            return "Ошибка обработки данных"
        case .unknown:
            return "Неизвестная ошибка"
        }
    }
}
