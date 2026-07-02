import Testing
@testable import KOKOFriend

@MainActor
struct FriendViewModelTests {
    @Test
    func loadFriendsOnlyMergesDuplicateFriendIDUsingNewerUpdateDate() async {
        let dataSource = StubFriendDataSource(
            friendsByScenario: [
                .friendsOnly: [
                    makeFriend(name: "舊資料", status: .completed, fid: "001", updateDate: "20200101"),
                    makeFriend(name: "新資料", status: .inviting, fid: "001", updateDate: "2020/02/01"),
                    makeFriend(name: "另一位好友", status: .completed, fid: "002", updateDate: "20200115")
                ]
            ]
        )
        let viewModel = FriendViewModel(scenario: .friendsOnly, dataSource: dataSource)

        await viewModel.load()

        #expect(viewModel.state == .loaded)
        #expect(viewModel.friends.count == 2)
        #expect(viewModel.friends.contains { $0.name == "新資料" })
        #expect(!viewModel.friends.contains { $0.name == "舊資料" })
    }

    @Test
    func updateSearchKeywordFiltersFriendsByName() async {
        let dataSource = StubFriendDataSource(
            friendsByScenario: [
                .friendsOnly: [
                    makeFriend(name: "洪佳好", status: .completed, fid: "001", updateDate: "20200101"),
                    makeFriend(name: "黃靖僑", status: .completed, fid: "002", updateDate: "20200102")
                ]
            ]
        )
        let viewModel = FriendViewModel(scenario: .friendsOnly, dataSource: dataSource)
        await viewModel.load()

        viewModel.updateSearchKeyword("洪")

        #expect(viewModel.filteredFriends.map(\.name) == ["洪佳好"])
    }

    @Test
    func invitationListIsCollapsedByDefaultAndCanExpand() async {
        let dataSource = StubFriendDataSource(
            friendsByScenario: [
                .friendsWithInvitations: [
                    makeFriend(name: "彭安亭", status: .inviteSent, fid: "001", updateDate: "20200101"),
                    makeFriend(name: "施君凌", status: .inviteSent, fid: "002", updateDate: "20200102"),
                    makeFriend(name: "黃靖僑", status: .completed, fid: "003", updateDate: "20200103")
                ]
            ]
        )
        let viewModel = FriendViewModel(scenario: .friendsWithInvitations, dataSource: dataSource)

        await viewModel.load()

        #expect(viewModel.isInvitationExpanded == false)
        #expect(viewModel.displayedInvitations.count == 1)
        #expect(viewModel.hiddenInvitationCount == 1)

        viewModel.toggleInvitationExpanded()

        #expect(viewModel.isInvitationExpanded)
        #expect(viewModel.displayedInvitations.count == 2)
        #expect(viewModel.hiddenInvitationCount == 0)
    }

    @Test
    func loadResetsInvitationListToCollapsedState() async {
        let dataSource = StubFriendDataSource(
            friendsByScenario: [
                .friendsWithInvitations: [
                    makeFriend(name: "彭安亭", status: .inviteSent, fid: "001", updateDate: "20200101"),
                    makeFriend(name: "施君凌", status: .inviteSent, fid: "002", updateDate: "20200102")
                ]
            ]
        )
        let viewModel = FriendViewModel(scenario: .friendsWithInvitations, dataSource: dataSource)
        await viewModel.load()
        viewModel.toggleInvitationExpanded()

        await viewModel.load()

        #expect(viewModel.isInvitationExpanded == false)
        #expect(viewModel.displayedInvitations.count == 1)
    }

    @Test
    func emptyScenarioHasNoContent() async {
        let dataSource = StubFriendDataSource(friendsByScenario: [.empty: []])
        let viewModel = FriendViewModel(scenario: .empty, dataSource: dataSource)

        await viewModel.load()

        #expect(viewModel.state == .loaded)
        #expect(!viewModel.hasContent)
        #expect(viewModel.filteredFriends.isEmpty)
        #expect(viewModel.invitations.isEmpty)
    }

    @Test
    func friendBadgeCountsInvitingFriendsAndSortsInvitingThenTopFriends() async {
        let dataSource = StubFriendDataSource(
            friendsByScenario: [
                .friendsWithInvitations: [
                    makeFriend(name: "上方邀請卡", status: .inviteSent, fid: "001", updateDate: "20200101"),
                    makeFriend(name: "一般好友", status: .completed, fid: "002", updateDate: "20200104"),
                    makeFriend(name: "置頂好友", status: .completed, isTop: "1", fid: "003", updateDate: "20200103"),
                    makeFriend(name: "邀請中一", status: .inviting, fid: "004", updateDate: "20200102"),
                    makeFriend(name: "邀請中二", status: .inviting, fid: "005", updateDate: "20200105")
                ]
            ]
        )
        let viewModel = FriendViewModel(scenario: .friendsWithInvitations, dataSource: dataSource)

        await viewModel.load()

        #expect(viewModel.friendBadgeText == "2")
        #expect(viewModel.invitations.map(\.name) == ["上方邀請卡"])
        #expect(viewModel.filteredFriends.map(\.name) == ["邀請中二", "邀請中一", "置頂好友", "一般好友"])
    }
}

private struct StubFriendDataSource: FriendDataSource {
    let user: User
    let friendsByScenario: [FriendScenario: [Friend]]

    init(
        user: User = User(name: "蔡國泰", kokoid: "Mike"),
        friendsByScenario: [FriendScenario: [Friend]]
    ) {
        self.user = user
        self.friendsByScenario = friendsByScenario
    }

    func fetchUser() async throws -> User {
        user
    }

    func fetchFriends(for scenario: FriendScenario) async throws -> [Friend] {
        friendsByScenario[scenario] ?? []
    }
}

private func makeFriend(
    name: String,
    status: FriendStatus,
    isTop: String = "0",
    fid: String,
    updateDate: String
) -> Friend {
    Friend(
        name: name,
        status: status,
        isTop: isTop,
        fid: fid,
        updateDate: updateDate
    )
}
