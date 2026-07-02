import UIKit
import SnapKit

final class FriendViewController: UIViewController {
    private let viewModel: FriendViewModel
    private let tableView = UITableView(frame: .zero, style: .plain)
    private let bottomNavigationView = BottomNavigationView()
    private let loadingIndicator = UIActivityIndicatorView(style: .large)
    private let refreshControl = UIRefreshControl()

    private var loadTask: Task<Void, Never>?
    private weak var searchHeaderView: FriendSearchHeaderView?

    init(viewModel: FriendViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        loadTask?.cancel()
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = viewModel.title
        view.backgroundColor = .systemBackground
        configureNavigationItems()
        configureTableView()
        configureBottomNavigation()
        configureLoadingIndicator()
        bindViewModel()
        loadTask = Task { await viewModel.load() }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        resizeTableHeaderIfNeeded()
    }

    private func configureNavigationItems() {
        let atmItem = UIBarButtonItem(
            image: UIImage(named: "icNavPinkWithdraw")?.withRenderingMode(.alwaysOriginal),
            style: .plain,
            target: self,
            action: #selector(didTapATMButton)
        )
        let transferItem = UIBarButtonItem(
            image: UIImage(named: "icNavPinkTransfer")?.withRenderingMode(.alwaysOriginal),
            style: .plain,
            target: nil,
            action: nil
        )
        navigationItem.hidesBackButton = true
        navigationItem.leftItemsSupplementBackButton = false
        navigationItem.leftBarButtonItems = [atmItem, transferItem]
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(named: "icNavPinkScan")?.withRenderingMode(.alwaysOriginal),
            style: .plain,
            target: nil,
            action: nil
        )
        navigationController?.navigationBar.tintColor = .kokoPink
    }

    private func configureTableView() {
        tableView.backgroundColor = .systemBackground
        tableView.separatorStyle = .none
        tableView.dataSource = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 74
        tableView.keyboardDismissMode = .onDrag
        refreshControl.addTarget(self, action: #selector(didPullToRefresh), for: .valueChanged)
        tableView.refreshControl = refreshControl
        tableView.register(FriendCell.self, forCellReuseIdentifier: FriendCell.reuseIdentifier)

        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide)
            make.leading.trailing.equalToSuperview()
        }
    }

    private func configureBottomNavigation() {
        view.addSubview(bottomNavigationView)
        bottomNavigationView.snp.makeConstraints { make in
            make.top.equalTo(tableView.snp.bottom)
            make.leading.trailing.bottom.equalToSuperview()
            make.height.equalTo(84)
        }
    }

    private func configureLoadingIndicator() {
        loadingIndicator.hidesWhenStopped = true
        view.addSubview(loadingIndicator)
        loadingIndicator.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
    }

    private func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            self?.render(state: state)
        }
    }

    private func render(state: FriendViewModel.State) {
        switch state {
        case .idle:
            break
        case .loading:
            if !refreshControl.isRefreshing {
                loadingIndicator.startAnimating()
                tableView.tableHeaderView = nil
                tableView.reloadData()
            }
        case .loaded:
            loadingIndicator.stopAnimating()
            refreshControl.endRefreshing()
            configureHeader()
            tableView.reloadData()
        case .failed(let message):
            loadingIndicator.stopAnimating()
            refreshControl.endRefreshing()
            configureErrorHeader(message: message)
            tableView.reloadData()
        }
    }

    private func configureHeader() {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 0
        stackView.backgroundColor = .systemBackground

        let profileView = FriendProfileHeaderView()
        profileView.configure(user: viewModel.user)
        stackView.addArrangedSubview(profileView)

        if !viewModel.invitations.isEmpty {
            stackView.addArrangedSubview(makeInvitationContainer())
        }

        let hasListArea = !viewModel.friends.isEmpty || !viewModel.invitations.isEmpty
        if hasListArea {
            let searchHeaderView = FriendSearchHeaderView()
            searchHeaderView.delegate = self
            searchHeaderView.configure(friendBadgeText: viewModel.friendBadgeText)
            self.searchHeaderView = searchHeaderView
            stackView.addArrangedSubview(searchHeaderView)
        } else {
            stackView.addArrangedSubview(EmptyFriendView())
        }

        tableView.tableHeaderView = stackView
        resizeTableHeaderIfNeeded()
    }

    private func configureErrorHeader(message: String) {
        let label = UILabel()
        label.text = message
        label.textColor = .kokoSecondaryText
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.textAlignment = .center
        label.numberOfLines = 0

        let container = UIView()
        container.addSubview(label)
        label.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(80)
            make.leading.trailing.equalToSuperview().inset(24)
            make.bottom.equalToSuperview().offset(-80)
        }

        tableView.tableHeaderView = container
        resizeTableHeaderIfNeeded()
    }

    private func makeInvitationContainer() -> UIView {
        let invitationListView = InvitationListView()
        invitationListView.configure(
            displayedInvitations: viewModel.displayedInvitations,
            hiddenCount: viewModel.hiddenInvitationCount,
            isExpanded: viewModel.isInvitationExpanded
        )
        invitationListView.onToggle = { [weak self] in
            self?.viewModel.toggleInvitationExpanded()
        }
        return invitationListView
    }

    private func resizeTableHeaderIfNeeded() {
        guard let headerView = tableView.tableHeaderView else { return }

        let targetSize = CGSize(
            width: tableView.bounds.width,
            height: UIView.layoutFittingCompressedSize.height
        )
        let fittingSize = headerView.systemLayoutSizeFitting(
            targetSize,
            withHorizontalFittingPriority: .required,
            verticalFittingPriority: .fittingSizeLevel
        )

        if headerView.frame.height != fittingSize.height || headerView.frame.width != tableView.bounds.width {
            headerView.frame = CGRect(origin: .zero, size: CGSize(width: tableView.bounds.width, height: fittingSize.height))
            tableView.tableHeaderView = headerView
        }
    }

    @objc private func didPullToRefresh() {
        loadTask?.cancel()
        loadTask = Task { await viewModel.load() }
    }

    @objc private func didTapATMButton() {
        navigationController?.popViewController(animated: true)
    }

    private func scrollSearchHeaderToNavigationBar() {
        guard let searchHeaderView else { return }
        resizeTableHeaderIfNeeded()

        let searchFrame = searchHeaderView.convert(searchHeaderView.bounds, to: tableView)
        let minimumOffsetY = -tableView.adjustedContentInset.top
        let maximumOffsetY = max(minimumOffsetY, tableView.contentSize.height - tableView.bounds.height + tableView.adjustedContentInset.bottom)
        let targetOffsetY = min(max(searchFrame.minY - tableView.adjustedContentInset.top, minimumOffsetY), maximumOffsetY)

        tableView.setContentOffset(CGPoint(x: 0, y: targetOffsetY), animated: true)
    }
}

extension FriendViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.filteredFriends.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: FriendCell.reuseIdentifier,
            for: indexPath
        ) as? FriendCell else {
            return UITableViewCell()
        }
        cell.configure(friend: viewModel.filteredFriends[indexPath.row])
        return cell
    }
}

extension FriendViewController: FriendSearchHeaderViewDelegate {
    func friendSearchHeaderView(_ view: FriendSearchHeaderView, didChangeKeyword keyword: String) {
        viewModel.updateSearchKeyword(keyword)
        tableView.reloadData()
    }

    func friendSearchHeaderViewDidBeginEditing(_ view: FriendSearchHeaderView) {
        scrollSearchHeaderToNavigationBar()
    }
}
