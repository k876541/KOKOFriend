import UIKit
import SnapKit

final class BottomNavigationView: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        configureLayout()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func configureLayout() {
        backgroundColor = .systemBackground
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.08
        layer.shadowOffset = CGSize(width: 0, height: -3)
        layer.shadowRadius = 8

        let items = [
            makeItem(imageName: "icTabbarProductsOff"),
            makeItem(imageName: "icTabbarFriendsOn"),
            UIView(),
            makeItem(imageName: "icTabbarManageOff"),
            makeItem(imageName: "icTabbarSettingOff")
        ]

        let stackView = UIStackView(arrangedSubviews: items)
        stackView.axis = .horizontal
        stackView.distribution = .fillEqually
        stackView.alignment = .center

        addSubview(stackView)
        stackView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(8)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalTo(safeAreaLayoutGuide).offset(-4)
        }

        let homeImageView = UIImageView(image: UIImage(named: "icTabbarHomeOff"))
        homeImageView.contentMode = .scaleAspectFit
        addSubview(homeImageView)
        homeImageView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().offset(-20)
            make.width.height.equalTo(76)
        }
    }

    private func makeItem(imageName: String) -> UIView {
        let container = UIView()
        let imageView = UIImageView(image: UIImage(named: imageName))
        imageView.contentMode = .scaleAspectFit

        container.addSubview(imageView)
        imageView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.height.lessThanOrEqualTo(56)
        }
        return container
    }
}
