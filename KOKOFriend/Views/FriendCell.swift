import UIKit
import SnapKit

final class FriendCell: UITableViewCell {
    static let reuseIdentifier = "FriendCell"

    private let starImageView = UIImageView()
    private let avatarView = UIImageView()
    private let nameLabel = UILabel()
    private let transferButton = UIButton(type: .system)
    private let invitedButton = UIButton(type: .system)
    private let moreButton = UIButton(type: .system)

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        configureLayout()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(friend: Friend) {
        nameLabel.text = friend.name
        starImageView.isHidden = !friend.isTopFriend
        invitedButton.isHidden = friend.status != .inviting
        moreButton.isHidden = friend.status == .inviting
    }

    private func configureLayout() {
        selectionStyle = .none
        backgroundColor = .systemBackground

        starImageView.image = UIImage(systemName: "star.fill")
        starImageView.tintColor = .systemYellow

        avatarView.image = UIImage(named: "imgFriendsList")
        avatarView.contentMode = .scaleAspectFit

        nameLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        nameLabel.textColor = .kokoText

        transferButton.setTitle("轉帳", for: .normal)
        transferButton.titleLabel?.font = .systemFont(ofSize: 15, weight: .bold)
        transferButton.tintColor = .kokoPink
        transferButton.layer.borderColor = UIColor.kokoPink.cgColor
        transferButton.layer.borderWidth = 1.5
        transferButton.layer.cornerRadius = 3

        invitedButton.setTitle("邀請中", for: .normal)
        invitedButton.titleLabel?.font = .systemFont(ofSize: 15, weight: .bold)
        invitedButton.tintColor = .kokoSecondaryText
        invitedButton.layer.borderColor = UIColor.kokoSecondaryText.cgColor
        invitedButton.layer.borderWidth = 1
        invitedButton.layer.cornerRadius = 3
        invitedButton.isUserInteractionEnabled = false

        moreButton.setImage(UIImage(systemName: "ellipsis"), for: .normal)
        moreButton.tintColor = .kokoSecondaryText

        let separatorView = UIView()
        separatorView.backgroundColor = .kokoSeparator

        contentView.addSubview(starImageView)
        contentView.addSubview(avatarView)
        contentView.addSubview(nameLabel)
        contentView.addSubview(transferButton)
        contentView.addSubview(invitedButton)
        contentView.addSubview(moreButton)
        contentView.addSubview(separatorView)

        starImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(24)
            make.centerY.equalTo(avatarView)
            make.width.height.equalTo(20)
        }

        avatarView.snp.makeConstraints { make in
            make.leading.equalTo(starImageView.snp.trailing).offset(14)
            make.top.equalToSuperview().offset(10)
            make.width.height.equalTo(52)
        }

        nameLabel.snp.makeConstraints { make in
            make.leading.equalTo(avatarView.snp.trailing).offset(16)
            make.centerY.equalTo(avatarView)
            make.trailing.lessThanOrEqualTo(transferButton.snp.leading).offset(-12)
        }

        transferButton.snp.makeConstraints { make in
            make.centerY.equalTo(avatarView)
            make.trailing.equalTo(invitedButton.snp.leading).offset(-10)
            make.width.equalTo(58)
            make.height.equalTo(32)
        }

        invitedButton.snp.makeConstraints { make in
            make.centerY.equalTo(avatarView)
            make.trailing.equalToSuperview().offset(-24)
            make.width.equalTo(70)
            make.height.equalTo(32)
        }

        moreButton.snp.makeConstraints { make in
            make.centerY.equalTo(avatarView)
            make.trailing.equalToSuperview().offset(-24)
            make.width.height.equalTo(32)
        }

        separatorView.snp.makeConstraints { make in
            make.leading.equalTo(nameLabel)
            make.trailing.equalToSuperview().offset(-24)
            make.top.equalTo(avatarView.snp.bottom).offset(10)
            make.height.equalTo(1)
            make.bottom.equalToSuperview()
        }
    }
}
