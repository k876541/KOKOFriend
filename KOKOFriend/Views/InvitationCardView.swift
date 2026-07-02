import UIKit
import SnapKit

final class InvitationCardView: UIView {
    private let avatarView = UIImageView()
    private let nameLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        configureLayout()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(friend: Friend) {
        nameLabel.text = friend.name
    }

    private func configureLayout() {
        backgroundColor = .systemBackground
        layer.cornerRadius = 8
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.08
        layer.shadowOffset = CGSize(width: 0, height: 6)
        layer.shadowRadius = 18

        avatarView.image = UIImage(named: "imgFriendsList")
        avatarView.contentMode = .scaleAspectFit

        nameLabel.font = .systemFont(ofSize: 18, weight: .semibold)
        nameLabel.textColor = .kokoText

        let messageLabel = UILabel()
        messageLabel.text = "邀請你成為好友 :)"
        messageLabel.font = .systemFont(ofSize: 14, weight: .regular)
        messageLabel.textColor = .kokoSecondaryText

        let labelStackView = UIStackView(arrangedSubviews: [nameLabel, messageLabel])
        labelStackView.axis = .vertical
        labelStackView.spacing = 4

        let acceptButton = makeImageButton(imageName: "btnFriendsAgree")
        let rejectButton = makeImageButton(imageName: "btnFriendsDelet")

        addSubview(avatarView)
        addSubview(labelStackView)
        addSubview(acceptButton)
        addSubview(rejectButton)

        avatarView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(20)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(48)
        }

        labelStackView.snp.makeConstraints { make in
            make.leading.equalTo(avatarView.snp.trailing).offset(14)
            make.centerY.equalToSuperview()
            make.trailing.lessThanOrEqualTo(acceptButton.snp.leading).offset(-12)
        }

        rejectButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-18)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(44)
        }

        acceptButton.snp.makeConstraints { make in
            make.trailing.equalTo(rejectButton.snp.leading).offset(-12)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(44)
        }

        snp.makeConstraints { make in
            make.height.equalTo(84)
        }
    }

    private func makeImageButton(imageName: String) -> UIButton {
        let button = UIButton(type: .system)
        button.setImage(UIImage(named: imageName)?.withRenderingMode(.alwaysOriginal), for: .normal)
        button.backgroundColor = .systemBackground
        return button
    }
}
