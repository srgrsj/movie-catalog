import UIKit
import SnapKit
import Kingfisher

final class FavoriteMovieCell: UICollectionViewCell {
    static let identifier = "FavoriteMovieCell"
    
    private let imageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.layer.cornerRadius = 8
        return iv
    }()
    
    private lazy var removeButton: UIButton = {
        let button = UIButton(type: .custom)
        button.tintColor = .white
        button.backgroundColor = UIColor(named: "Gray")
        button.layer.cornerRadius = 6
        button.clipsToBounds = true
        button.setImage(UIImage(named: "Remove"), for: .normal)
        button.imageView?.contentMode = .scaleAspectFit
        button.addTarget(self, action: #selector(removeButtonTapped), for: .touchUpInside)
        button.accessibilityLabel = "Удалить из избранного"
        return button
    }()
    
    private var onRemoveTapped: (() -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        contentView.addSubview(imageView)
        contentView.addSubview(removeButton)
        imageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        removeButton.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(4)
            make.trailing.equalToSuperview().inset(3)
            make.height.width.equalTo(12)
        }
    }
    
    func configure(with posterURL: String?, onRemoveTapped: @escaping () -> Void) {
        self.onRemoveTapped = onRemoveTapped
        if let urlString = posterURL, let url = URL(string: urlString) {
            imageView.kf.setImage(
                with: url,
                options: [
                    .transition(.fade(0.2)),
                    .cacheOriginalImage
                ]
            )
        } else {
            imageView.image = nil
        }
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        imageView.kf.cancelDownloadTask()
        imageView.image = nil
        onRemoveTapped = nil
    }
    
    @objc private func removeButtonTapped() {
        onRemoveTapped?()
    }
}

