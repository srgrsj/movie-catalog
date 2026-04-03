import Foundation
import Alamofire

protocol APIClient {
    func request<T: Decodable, P: Encodable>(
        _ url: URLConvertible,
        method: HTTPMethod,
        parameters: P?,
        headers: HTTPHeaders?,
        completion: @escaping (Result<T, NetworkError>) -> Void
    )
}

final class AlamofireAPIClient: APIClient {
    private let session: Session
    private let jsonEncoder: JSONEncoder
    private let jsonDecoder: JSONDecoder

    init(session: Session = .default) {
        self.session = session

        let enc = JSONEncoder()
        enc.dateEncodingStrategy = .iso8601
        self.jsonEncoder = enc

        let dec = JSONDecoder()
        dec.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let string = try container.decode(String.self)

            let isoWithFraction = ISO8601DateFormatter()
            isoWithFraction.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            if let d = isoWithFraction.date(from: string) { return d }

            let isoNoFraction = ISO8601DateFormatter()
            isoNoFraction.formatOptions = [.withInternetDateTime]
            if let d = isoNoFraction.date(from: string) { return d }


            let formatterPatterns = [
                "yyyy-MM-dd'T'HH:mm:ss.SSSSSSSXXXXX",
                "yyyy-MM-dd'T'HH:mm:ss.SSSSSSXXXXX",
                "yyyy-MM-dd'T'HH:mm:ss.SSSSSXXXXX",
                "yyyy-MM-dd'T'HH:mm:ss.SSSSXXXXX",
                "yyyy-MM-dd'T'HH:mm:ss.SSSXXXXX",
                "yyyy-MM-dd'T'HH:mm:ss.SSSSSSSZ",
                "yyyy-MM-dd'T'HH:mm:ss.SSSSSSZ",
                "yyyy-MM-dd'T'HH:mm:ss.SSSSSZ",
                "yyyy-MM-dd'T'HH:mm:ss.SSSSZ",
                "yyyy-MM-dd'T'HH:mm:ss.SSSZ",
                "yyyy-MM-dd'T'HH:mm:ss.SSSSSSS",
                "yyyy-MM-dd'T'HH:mm:ss.SSSSSS",
                "yyyy-MM-dd'T'HH:mm:ss.SSSSS",
                "yyyy-MM-dd'T'HH:mm:ss.SSSS",
                "yyyy-MM-dd'T'HH:mm:ss.SSS",
                "yyyy-MM-dd'T'HH:mm:ss",
                "yyyy-MM-dd'T'HH:mm:ssZ"
            ]

            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "en_US_POSIX")
            for pattern in formatterPatterns {
                formatter.dateFormat = pattern
                if let d = formatter.date(from: string) { return d }
            }

            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Invalid date format: \(string)")
        }
        self.jsonDecoder = dec
    }

    convenience init(tokenProvider: @escaping () -> String?) {
        let configuration = URLSessionConfiguration.af.default
        let interceptor = AuthInterceptor(tokenProvider: tokenProvider)
        let session = Session(configuration: configuration, interceptor: interceptor)
        self.init(session: session)
    }

    func request<T: Decodable, P: Encodable>(
        _ url: URLConvertible,
        method: HTTPMethod,
        parameters: P?,
        headers: HTTPHeaders?,
        completion: @escaping (Result<T, NetworkError>) -> Void
    ) {
        let request: DataRequest
        if let params = parameters {
            request = session.request(
                url,
                method: method,
                parameters: params,
                encoder: JSONParameterEncoder(encoder: jsonEncoder),
                headers: headers
            )
        } else {
            request = session.request(
                url,
                method: method,
                headers: headers
            )
        }

        request
            .validate(statusCode: 200..<300)
            .responseDecodable(of: T.self, decoder: jsonDecoder) { response in
                self.logResponse(response)
                
                switch response.result {
                case .success(let decoded):
                    completion(.success(decoded))
                case .failure:
                    if (response.response?.statusCode).map({ (200..<300).contains($0) }) == true,
                       response.data?.isEmpty != false,
                       T.self == EmptyResponse.self,
                       let empty = EmptyResponse() as? T {
                        completion(.success(empty))
                        return
                    }
                    if let data = response.data {
                        if let apiError = try? self.jsonDecoder.decode(APIErrorResponse.self, from: data),
                           let message = apiError.firstErrorMessage {
                            completion(.failure(.server(message: message)))
                        } else {
                            let message = String(data: data, encoding: .utf8) ?? "Ошибка сервера"
                            completion(.failure(.server(message: message)))
                        }
                    } else {
                        completion(.failure(.network(response.error?.localizedDescription ?? "Ошибка сети")))
                    }
                }
            }
    }
    
    private func logResponse<T>(_ response: DataResponse<T, AFError>) {
        print("=== API Response ===")
        print("URL: \(response.request?.url?.absoluteString ?? "N/A")")
        print("Method: \(response.request?.httpMethod ?? "N/A")")
        print("Status Code: \(response.response?.statusCode ?? -1)")
        
        if let headers = response.request?.allHTTPHeaderFields {
            print("Request Headers: \(headers)")
        }
        
        if let bodyData = response.request?.httpBody,
           let bodyString = String(data: bodyData, encoding: .utf8) {
            print("Request Body: \(bodyString)")
        }
        
        if let data = response.data,
           let responseString = String(data: data, encoding: .utf8) {
            print("Response Body: \(responseString)")
        } else {
            print("Response Body: Empty or not decodable")
        }
        
        if let error = response.error {
            print("Error: \(error.localizedDescription)")
        }
        
        print("====================\n")
    }
}
