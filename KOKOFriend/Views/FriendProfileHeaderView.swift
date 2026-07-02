import UIKit
import SnapKit

final class FriendProfileHeaderView: UIView {
    private let nameLabel = UILabel()
    private let kokoIDLabel = UILabel()
    private let avatarView = UIImageView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        configureLayout()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(user: User?) {
        nameLabel.text = user?.name ?? "紫琳"
        let kokoID = user?.kokoid ?? "olylinhuang"
        kokoIDLabel.text = "KOKO ID：\(kokoID)"
    }

    private func configureLayout() {
        nameLabel.font = .systemFont(ofSize: 20, weight: .semibold)
        nameLabel.textColor = .kokoText

        kokoIDLabel.font = .systemFont(ofSize: 15, weight: .medium)
        kokoIDLabel.textColor = .kokoText

        let arrowView = UIImageView(image: UIImage(systemName: "chevron.right"))
        arrowView.tintColor = .kokoSecondaryText

        avatarView.image = UIImage(named: "imgFriendsList")
        avatarView.contentMode = .scaleAspectFit

        let idStackView = UIStackView(arrangedSubviews: [kokoIDLabel, arrowView])
        idStackView.axis = .horizontal
        idStackView.spacing = 6
        idStackView.alignment = .center

        let labelStackView = UIStackView(arrangedSubviews: [nameLabel, idStackView])
        labelStackView.axis = .vertical
        labelStackView.spacing = 8

        addSubview(labelStackView)
        addSubview(avatarView)

        labelStackView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(28)
            make.leading.equalToSuperview().offset(32)
            make.bottom.equalToSuperview().offset(-24)
        }

        avatarView.snp.makeConstraints { make in
            make.centerY.equalTo(labelStackView)
            make.trailing.equalToSuperview().offset(-32)
            make.leading.greaterThanOrEqualTo(labelStackView.snp.trailing).offset(20)
            make.width.height.equalTo(72)
        }

        arrowView.snp.makeConstraints { make in
            make.width.equalTo(9)
        }
    }
}
