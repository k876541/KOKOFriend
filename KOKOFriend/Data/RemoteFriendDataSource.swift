import Foundation

protocol FriendDataSource: Sendable {
    func fetchUser() async throws -> User
    func fetchFriends(for scenario: FriendScenario) async throws -> [Friend]
}

enum RemoteFriendDataSourceError: Error {
    case emptyUserResponse
    case invalidHTTPStatus(Int)
}

final class RemoteFriendDataSource: FriendDataSource {
    private let session: URLSession
    private let decoder = JSONDecoder()

    init(session: URLSession = .shared) {
        self.session = session
    }

    func fetchUser() async throws -> User {
        let users: [User] = try await loadResponse(from: Endpoint.user.url)
        guard let user = users.first else {
            throw RemoteFriendDataSourceError.emptyUserResponse
        }
        return user
    }

    func fetchFriends(for scenario: FriendScenario) async throws -> [Friend] {
        switch scenario {
        case .empty:
            return try await loadResponse(from: Endpoint.emptyFriends.url)
        case .friendsOnly:
            async let first: [Friend] = loadResponse(from: Endpoint.friendListOne.url)
            async let second: [Friend] = loadResponse(from: Endpoint.friendListTwo.url)
            return try await first + second
        case .friendsWithInvitations:
            return try await loadResponse(from: Endpoint.friendsWithInvitations.url)
        }
    }

    private func loadResponse<Value: Decodable>(from url: URL) async throws -> [Value] {
        logRequest(url: url)
        let (data, response) = try await session.data(from: url)

        if let httpResponse = response as? HTTPURLResponse,
           !(200...299).contains(httpResponse.statusCode) {
            throw RemoteFriendDataSourceError.invalidHTTPStatus(httpResponse.statusCode)
        }

        logResponse(url: url, data: data)
        return try decoder.decode(APIResponse<Value>.self, from: data).response
    }

    private func logRequest(url: URL) {
        print("""
        [KOKO][Request]
        source: remote api
        method: GET
        url: \(url.absoluteString)
        """)
    }

    private func logResponse(url: URL, data: Data) {
        let body = String(data: data, encoding: .utf8) ?? "<non-utf8 response>"
        print("""
        [KOKO][Response]
        url: \(url.absoluteString)
        body:
        \(body)
        """)
    }
}

private enum Endpoint {
    private static let baseURL = URL(string: "https://dimanyen.github.io")!

    case user
    case friendListOne
    case friendListTwo
    case friendsWithInvitations
    case emptyFriends

    var url: URL {
        switch self {
        case .user:
            return Self.baseURL.appending(path: "man.json")
        case .friendListOne:
            return Self.baseURL.appending(path: "friend1.json")
        case .friendListTwo:
            return Self.baseURL.appending(path: "friend2.json")
        case .friendsWithInvitations:
            return Self.baseURL.appending(path: "friend3.json")
        case .emptyFriends:
            return Self.baseURL.appending(path: "friend4.json")
        }
    }
}
