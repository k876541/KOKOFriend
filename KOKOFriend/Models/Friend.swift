import Foundation

enum FriendStatus: Int, Decodable, Sendable {
    case inviteSent = 0
    case completed = 1
    case inviting = 2
}

struct Friend: Decodable, Equatable, Sendable {
    let name: String
    let status: FriendStatus
    let isTop: String
    let fid: String
    let updateDate: String

    var isTopFriend: Bool {
        isTop == "1"
    }
}
