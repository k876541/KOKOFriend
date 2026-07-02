import UIKit
import SnapKit

final class ScenarioSelectionViewController: UIViewController {
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let stackView = UIStackView()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "KOKO 好友"
        view.backgroundColor = .systemBackground
        configureLayout()
    }

    private func configureLayout() {
        scrollView.alwaysBounceVertical = true
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)

        let titleLabel = UILabel()
        titleLabel.text = "選擇 Demo 情境"
        titleLabel.font = .systemFont(ofSize: 28, weight: .bold)
        titleLabel.textColor = .kokoText

        let descriptionLabel = UILabel()
        descriptionLabel.text = "按左上角的ATM 可以返回選擇頁"
        descriptionLabel.font = .systemFont(ofSize: 15, weight: .regular)
        descriptionLabel.textColor = .kokoSecondaryText
        descriptionLabel.numberOfLines = 0

        stackView.axis = .vertical
        stackView.spacing = 16

        contentView.addSubview(titleLabel)
        contentView.addSubview(descriptionLabel)
        contentView.addSubview(stackView)

        FriendScenario.allCases.forEach { scenario in
            stackView.addArrangedSubview(makeScenarioButton(for: scenario))
        }

        scrollView.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide)
            make.leading.trailing.bottom.equalToSuperview()
        }

        contentView.snp.makeConstraints { make in
            make.edges.equalTo(scrollView.contentLayoutGuide)
            make.width.equalTo(scrollView.frameLayoutGuide)
        }

        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(48)
            make.leading.trailing.equalToSuperview().inset(24)
        }

        descriptionLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(12)
            make.leading.trailing.equalTo(titleLabel)
        }

        stackView.snp.makeConstraints { make in
            make.top.equalTo(descriptionLabel.snp.bottom).offset(40)
            make.leading.trailing.equalTo(titleLabel)
            make.bottom.equalToSuperview().offset(-40)
        }
    }

    private func makeScenarioButton(for scenario: FriendScenario) -> UIButton {
        var configuration = UIButton.Configuration.filled()
        configuration.title = scenario.title
        configuration.subtitle = scenario.subtitle
        configuration.image = UIImage(systemName: "chevron.right.circle.fill")
        configuration.imagePlacement = .trailing
        configuration.imagePadding = 12
        configuration.titleAlignment = .leading
        configuration.baseBackgroundColor = .kokoPink
        configuration.baseForegroundColor = .white
        configuration.cornerStyle = .medium
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 16, leading: 18, bottom: 16, trailing: 18)

        let button = UIButton(configuration: configuration)
        button.contentHorizontalAlignment = .fill
        button.snp.makeConstraints { make in
            make.height.greaterThanOrEqualTo(72)
        }
        button.addAction(UIAction { [weak self] _ in
            self?.showFriendPage(for: scenario)
        }, for: .touchUpInside)
        return button
    }

    private func showFriendPage(for scenario: FriendScenario) {
        let viewModel = FriendViewModel(
            scenario: scenario,
            dataSource: RemoteFriendDataSource()
        )
        let viewController = FriendViewController(viewModel: viewModel)
        navigationController?.pushViewController(viewController, animated: true)
    }
}
