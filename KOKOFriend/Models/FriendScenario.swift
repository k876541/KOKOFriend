import Foundation

enum FriendScenario: CaseIterable, Sendable {
    case empty
    case friendsOnly
    case friendsWithInvitations

    var title: String {
        switch self {
        case .empty:
            return "無好友畫面"
        case .friendsOnly:
            return "只有好友列表"
        case .friendsWithInvitations:
            return "好友列表含邀請"
        }
    }

    var subtitle: String {
        switch self {
        case .empty:
            return "呼叫 friend4 API"
        case .friendsOnly:
            return "合併 friend1 與 friend2 API"
        case .friendsWithInvitations:
            return "呼叫 friend3 API"
        }
    }
}
