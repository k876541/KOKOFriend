import Foundation

@MainActor
final class FriendViewModel {
    enum State: Equatable {
        case idle
        case loading
        case loaded
        case failed(String)
    }

    private let scenario: FriendScenario
    private let dataSource: FriendDataSource
    private var allFriends: [Friend] = []

    private(set) var state: State = .idle {
        didSet { onStateChange?(state) }
    }
    private(set) var user: User?
    private(set) var invitations: [Friend] = []
    private(set) var friends: [Friend] = []
    private(set) var filteredFriends: [Friend] = []
    private(set) var keyword = ""
    private(set) var isInvitationExpanded = false

    var onStateChange: ((State) -> Void)?

    init(scenario: FriendScenario, dataSource: FriendDataSource) {
        self.scenario = scenario
        self.dataSource = dataSource
    }

    var title: String {
        scenario.title
    }

    var hasContent: Bool {
        !invitations.isEmpty || !filteredFriends.isEmpty
    }

    var friendBadgeText: String? {
        let count = allFriends.filter { $0.status == .inviting }.count
        return count > 0 ? "\(count)" : nil
    }

    var displayedInvitations: [Friend] {
        isInvitationExpanded ? invitations : Array(invitations.prefix(1))
    }

    var hiddenInvitationCount: Int {
        guard !isInvitationExpanded else { return 0 }
        return max(invitations.count - displayedInvitations.count, 0)
    }

    func load() async {
        state = .loading
        do {
            async let loadedUser = dataSource.fetchUser()
            async let loadedFriends = dataSource.fetchFriends(for: scenario)
            let (user, rawFriends) = try await (loadedUser, loadedFriends)

            self.user = user
            isInvitationExpanded = false
            allFriends = mergedFriendsIfNeeded(rawFriends)
            applySections()
            applySearch(keyword)
            state = .loaded
        } catch {
            state = .failed("資料載入失敗，請稍後再試。")
        }
    }

    func updateSearchKeyword(_ keyword: String) {
        self.keyword = keyword
        applySearch(keyword)
    }

    func toggleInvitationExpanded() {
        guard invitations.count > 1 else { return }
        isInvitationExpanded.toggle()
        onStateChange?(state)
    }

    private func applySections() {
        invitations = allFriends
            .filter { $0.status == .inviteSent }
            .sorted(by: friendSortOrder)

        friends = allFriends
            .filter { $0.status == .completed || $0.status == .inviting }
            .sorted(by: friendSortOrder)
    }

    private func applySearch(_ keyword: String) {
        let trimmedKeyword = keyword.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedKeyword.isEmpty else {
            filteredFriends = friends
            return
        }
        filteredFriends = friends.filter {
            $0.name.localizedCaseInsensitiveContains(trimmedKeyword)
        }
    }

    private func mergedFriendsIfNeeded(_ friends: [Friend]) -> [Friend] {
        guard scenario == .friendsOnly else { return friends }

        var mergedByID: [String: Friend] = [:]
        for friend in friends {
            guard let existing = mergedByID[friend.fid] else {
                mergedByID[friend.fid] = friend
                continue
            }
            if compareUpdateDate(friend.updateDate, existing.updateDate) == .orderedDescending {
                mergedByID[friend.fid] = friend
            }
        }
        return Array(mergedByID.values)
    }

    private func friendSortOrder(lhs: Friend, rhs: Friend) -> Bool {
        let lhsPriority = listPriority(for: lhs)
        let rhsPriority = listPriority(for: rhs)
        if lhsPriority != rhsPriority {
            return lhsPriority < rhsPriority
        }
        if lhs.isTopFriend != rhs.isTopFriend {
            return lhs.isTopFriend
        }
        let comparison = compareUpdateDate(lhs.updateDate, rhs.updateDate)
        if comparison != .orderedSame {
            return comparison == .orderedDescending
        }
        return lhs.fid < rhs.fid
    }

    private func listPriority(for friend: Friend) -> Int {
        switch friend.status {
        case .inviting:
            return 0
        case .completed where friend.isTopFriend:
            return 1
        case .completed:
            return 2
        case .inviteSent:
            return 3
        }
    }

    private func compareUpdateDate(_ lhs: String, _ rhs: String) -> ComparisonResult {
        guard let lhsDate = DateParser.updateDate(from: lhs),
              let rhsDate = DateParser.updateDate(from: rhs) else {
            return lhs.compare(rhs)
        }
        if lhsDate > rhsDate { return .orderedDescending }
        if lhsDate < rhsDate { return .orderedAscending }
        return .orderedSame
    }
}

private enum DateParser {
    private static let compactFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyyMMdd"
        return formatter
    }()

    private static let slashFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy/MM/dd"
        return formatter
    }()

    static func updateDate(from text: String) -> Date? {
        compactFormatter.date(from: text) ?? slashFormatter.date(from: text)
    }
}
