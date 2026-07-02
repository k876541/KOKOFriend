import UIKit
import SnapKit

final class EmptyFriendView: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        configureLayout()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func configureLayout() {
        let imageView = UIImageView(image: UIImage(named: "imgFriendsEmpty"))
        imageView.contentMode = .scaleAspectFit

        let titleLabel = UILabel()
        titleLabel.text = "就從加好友開始吧 :)"
        titleLabel.font = .systemFont(ofSize: 22, weight: .bold)
        titleLabel.textColor = .kokoText
        titleLabel.textAlignment = .center

        let messageLabel = UILabel()
        messageLabel.text = "與好友們一起用 KOKO 聊起來！\n還能互相收付款、發紅包喔 :)"
        messageLabel.font = .systemFont(ofSize: 15, weight: .regular)
        messageLabel.textColor = .kokoSecondaryText
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0

        var configuration = UIButton.Configuration.filled()
        configuration.title = "加好友"
        configuration.image = UIImage(named: "icAddFriendWhite")
        configuration.imagePlacement = .trailing
        configuration.imagePadding = 12
        configuration.baseBackgroundColor = .kokoGreen
        configuration.baseForegroundColor = .white
        configuration.cornerStyle = .capsule
        let addButton = UIButton(configuration: configuration)

        let hintLabel = UILabel()
        hintLabel.text = "幫助好友更快找到你？ 設定 KOKO ID"
        hintLabel.font = .systemFont(ofSize: 14, weight: .regular)
        hintLabel.textColor = .kokoSecondaryText
        hintLabel.textAlignment = .center

        let stackView = UIStackView(arrangedSubviews: [imageView, titleLabel, messageLabel, addButton, hintLabel])
        stackView.axis = .vertical
        stackView.alignment = .center
        stackView.spacing = 16

        addSubview(stackView)
        stackView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(40)
            make.leading.trailing.equalToSuperview().inset(24)
            make.bottom.lessThanOrEqualToSuperview().offset(-24)
        }

        imageView.snp.makeConstraints { make in
            make.width.equalTo(245)
            make.height.equalTo(172)
        }

        addButton.snp.makeConstraints { make in
            make.width.equalTo(220)
            make.height.equalTo(52)
        }
    }
}
