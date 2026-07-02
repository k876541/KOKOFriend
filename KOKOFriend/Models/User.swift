import Foundation

struct User: Decodable, Equatable, Sendable {
    let name: String
    let kokoid: String
}
