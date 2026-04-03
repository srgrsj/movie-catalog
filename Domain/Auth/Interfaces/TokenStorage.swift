public protocol TokenStorage {
    func save(token: String) throws
    func readToken() -> String?
    func deleteToken() throws
}
