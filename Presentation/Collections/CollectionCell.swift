import UIKit
import SnapKit

final class CollectionCell: UITableViewCell {
    static let identifier = "CollectionCell"

    private let iconContainer: UIView = {
        let v = UIView()
        v.backgroundColor = .accent
        v.layer.cornerRadius = 22
        return v
    }()

    private let iconView: UIImageView = {
        let iv = UIImageView()
        iv.tintColor = .white
        iv.contentMode = .scaleAspectFit
        return iv
    }()

    private let titleLabel: UILabel = {
        let l = UILabel()
        l.textColor = .white
        l.font = .ibmPlexSansSemiBold(size: 16)
        return l
    }()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .clear
        selectionStyle = .none
        contentView.backgroundColor = .clear

        contentView.addSubview(iconContainer)
        iconContainer.addSubview(iconView)
        contentView.addSubview(titleLabel)

        iconContainer.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.centerY.equalToSuperview()
            make.size.equalTo(CGSize(width: 44, height: 44))
        }
        iconView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.size.equalTo(CGSize(width: 20, height: 20))
        }
        titleLabel.snp.makeConstraints { make in
            make.leading.equalTo(iconContainer.snp.trailing).offset(12)
            make.trailing.lessThanOrEqualToSuperview().offset(-12)
            make.centerY.equalTo(iconContainer)
        }
        accessoryType = .disclosureIndicator
        tintColor = .accent
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(title: String, iconName: String) {
        titleLabel.text = title
        if let image = UIImage(named: iconName) {
            iconView.image = image
        } else {
            iconView.image = UIImage(systemName: "heart")
        }
    }
}
