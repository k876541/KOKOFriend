import UIKit
import SnapKit

@MainActor
protocol FriendSearchHeaderViewDelegate: AnyObject {
    func friendSearchHeaderView(_ view: FriendSearchHeaderView, didChangeKeyword keyword: String)
    func friendSearchHeaderViewDidBeginEditing(_ view: FriendSearchHeaderView)
}

final class FriendSearchHeaderView: UIView {
    weak var delegate: FriendSearchHeaderViewDelegate?

    private let textField = UITextField()
    private let clearButton = UIButton(type: .system)
    private let friendBadgeLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        configureLayout()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(friendBadgeText: String?) {
        friendBadgeLabel.text = friendBadgeText
        friendBadgeLabel.isHidden = friendBadgeText == nil
    }

    private func configureLayout() {
        let friendLabel = UILabel()
        friendLabel.text = "好友"
        friendLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        friendLabel.textColor = .kokoText

        friendBadgeLabel.font = .systemFont(ofSize: 13, weight: .bold)
        friendBadgeLabel.textColor = .white
        friendBadgeLabel.textAlignment = .center
        friendBadgeLabel.backgroundColor = UIColor.kokoPink.withAlphaComponent(0.35)
        friendBadgeLabel.layer.cornerRadius = 11
        friendBadgeLabel.clipsToBounds = true

        let chatLabel = UILabel()
        chatLabel.text = "聊天"
        chatLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        chatLabel.textColor = .kokoText

        let chatBadgeLabel = UILabel()
        chatBadgeLabel.text = "99+"
        chatBadgeLabel.font = .systemFont(ofSize: 13, weight: .bold)
        chatBadgeLabel.textColor = .white
        chatBadgeLabel.textAlignment = .center
        chatBadgeLabel.backgroundColor = UIColor.kokoPink.withAlphaComponent(0.35)
        chatBadgeLabel.layer.cornerRadius = 11
        chatBadgeLabel.clipsToBounds = true

        let underlineView = UIView()
        underlineView.backgroundColor = .kokoPink
        underlineView.layer.cornerRadius = 2

        let friendStackView = UIStackView(arrangedSubviews: [friendLabel, friendBadgeLabel])
        friendStackView.axis = .horizontal
        friendStackView.spacing = 4
        friendStackView.alignment = .center

        let chatStackView = UIStackView(arrangedSubviews: [chatLabel, chatBadgeLabel])
        chatStackView.axis = .horizontal
        chatStackView.spacing = 4
        chatStackView.alignment = .center

        let tabStackView = UIStackView(arrangedSubviews: [friendStackView, chatStackView])
        tabStackView.axis = .horizontal
        tabStackView.spacing = 32
        tabStackView.alignment = .center

        let searchContainer = UIView()
        searchContainer.backgroundColor = .kokoSearchBackground
        searchContainer.layer.cornerRadius = 10

        let searchIcon = UIImageView(image: UIImage(systemName: "magnifyingglass"))
        searchIcon.tintColor = .kokoSecondaryText

        textField.placeholder = "想轉一筆給誰呢？"
        textField.font = .systemFont(ofSize: 16, weight: .regular)
        textField.textColor = .kokoText
        textField.clearButtonMode = .never
        textField.delegate = self
        textField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)

        clearButton.setImage(UIImage(systemName: "xmark.circle.fill"), for: .normal)
        clearButton.tintColor = .kokoSecondaryText
        clearButton.isHidden = true
        clearButton.addTarget(self, action: #selector(didTapClearButton), for: .touchUpInside)

        let addFriendButton = UIButton(type: .system)
        addFriendButton.setImage(UIImage(named: "icBtnAddFriends")?.withRenderingMode(.alwaysOriginal), for: .normal)

        addSubview(tabStackView)
        addSubview(underlineView)
        addSubview(searchContainer)
        addSubview(addFriendButton)
        searchContainer.addSubview(searchIcon)
        searchContainer.addSubview(textField)
        searchContainer.addSubview(clearButton)

        tabStackView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(16)
            make.leading.equalToSuperview().offset(32)
        }

        friendBadgeLabel.snp.makeConstraints { make in
            make.width.greaterThanOrEqualTo(22)
            make.height.equalTo(22)
        }

        chatBadgeLabel.snp.makeConstraints { make in
            make.width.greaterThanOrEqualTo(34)
            make.height.equalTo(22)
        }

        underlineView.snp.makeConstraints { make in
            make.top.equalTo(tabStackView.snp.bottom).offset(8)
            make.leading.equalTo(friendStackView)
            make.width.equalTo(32)
            make.height.equalTo(4)
        }

        searchContainer.snp.makeConstraints { make in
            make.top.equalTo(underlineView.snp.bottom).offset(24)
            make.leading.equalToSuperview().offset(32)
            make.trailing.equalTo(addFriendButton.snp.leading).offset(-16)
            make.height.equalTo(48)
            make.bottom.equalToSuperview().offset(-12)
        }

        addFriendButton.snp.makeConstraints { make in
            make.centerY.equalTo(searchContainer)
            make.trailing.equalToSuperview().offset(-32)
            make.width.height.equalTo(36)
        }

        searchIcon.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(14)
            make.centerY.equalToSuperview()
            make.width.equalTo(20)
        }

        textField.snp.makeConstraints { make in
            make.leading.equalTo(searchIcon.snp.trailing).offset(10)
            make.trailing.equalTo(clearButton.snp.leading).offset(-8)
            make.top.bottom.equalToSuperview()
        }

        clearButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-12)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(28)
        }
    }

    @objc private func textFieldDidChange() {
        let keyword = textField.text ?? ""
        clearButton.isHidden = keyword.isEmpty
        delegate?.friendSearchHeaderView(self, didChangeKeyword: keyword)
    }

    @objc private func didTapClearButton() {
        textField.text = ""
        clearButton.isHidden = true
        delegate?.friendSearchHeaderView(self, didChangeKeyword: "")
    }
}

extension FriendSearchHeaderView: UITextFieldDelegate {
    func textFieldDidBeginEditing(_ textField: UITextField) {
        delegate?.friendSearchHeaderViewDidBeginEditing(self)
    }
}
