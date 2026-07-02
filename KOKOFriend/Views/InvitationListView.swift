import UIKit
import SnapKit

final class InvitationListView: UIView {
    var onToggle: (() -> Void)?

    private let stackView = UIStackView()
    private let badgeLabel = UILabel()
    private let collapsedBackgroundView = UIView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        configureLayout()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(
        displayedInvitations: [Friend],
        hiddenCount: Int,
        isExpanded: Bool
    ) {
        stackView.arrangedSubviews.forEach { view in
            stackView.removeArrangedSubview(view)
            view.removeFromSuperview()
        }

        displayedInvitations.forEach { invitation in
            let cardView = InvitationCardView()
            cardView.configure(friend: invitation)
            stackView.addArrangedSubview(cardView)
        }

        collapsedBackgroundView.isHidden = isExpanded || hiddenCount == 0
        badgeLabel.isHidden = true
        badgeLabel.text = nil
        accessibilityLabel = isExpanded ? "收合邀請列表" : "展開邀請列表"
    }

    private func configureLayout() {
        layoutMargins = UIEdgeInsets(top: 12, left: 32, bottom: 18, right: 32)
        isAccessibilityElement = true
        accessibilityTraits = .button

        stackView.axis = .vertical
        stackView.spacing = 12

        collapsedBackgroundView.backgroundColor = .systemBackground
        collapsedBackgroundView.layer.cornerRadius = 8
        collapsedBackgroundView.layer.shadowColor = UIColor.black.cgColor
        collapsedBackgroundView.layer.shadowOpacity = 0.06
        collapsedBackgroundView.layer.shadowOffset = CGSize(width: 0, height: 5)
        collapsedBackgroundView.layer.shadowRadius = 14

        badgeLabel.font = .systemFont(ofSize: 16, weight: .bold)
        badgeLabel.textColor = .white
        badgeLabel.textAlignment = .center
        badgeLabel.backgroundColor = UIColor.systemYellow.withAlphaComponent(0.9)
        badgeLabel.layer.cornerRadius = 18
        badgeLabel.layer.borderWidth = 2
        badgeLabel.layer.borderColor = UIColor.white.cgColor
        badgeLabel.clipsToBounds = true

        addSubview(collapsedBackgroundView)
        addSubview(stackView)
        addSubview(badgeLabel)

        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(didTapInvitationList))
        addGestureRecognizer(tapGesture)

        stackView.snp.makeConstraints { make in
            make.edges.equalTo(layoutMarginsGuide)
        }

        collapsedBackgroundView.snp.makeConstraints { make in
            make.leading.trailing.equalTo(stackView).inset(16)
            make.top.equalTo(stackView).offset(18)
            make.height.equalTo(84)
        }

        badgeLabel.snp.makeConstraints { make in
            make.trailing.equalTo(layoutMarginsGuide).offset(14)
            make.centerY.equalTo(stackView.snp.top).offset(42)
            make.width.height.equalTo(36)
        }
    }

    @objc private func didTapInvitationList() {
        onToggle?()
    }
}
