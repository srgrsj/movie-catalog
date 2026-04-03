import UIKit
import SnapKit
import Kingfisher

final class CollectionMovieCell: UITableViewCell {
    static let identifier = "CollectionMovieCell"

    private let posterImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFit
        iv.clipsToBounds = true
        iv.backgroundColor = UIColor(named: "Gray")
        return iv
    }()

    private let titleLabel: UILabel = {
        let l = UILabel()
        l.textColor = .white
        l.font = .ibmPlexSansBold(size: 18)
        l.numberOfLines = 2
        return l
    }()

    private let overviewLabel: UILabel = {
        let l = UILabel()
        l.textColor = UIColor(named: "Gray")
        l.font = .ibmPlexSans(size: 14)
        l.numberOfLines = 3
        return l
    }()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .clear
        selectionStyle = .none

        contentView.addSubview(posterImageView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(overviewLabel)

        posterImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.top.equalToSuperview().offset(16)
            make.width.equalTo(56)
            make.height.equalTo(80)
            make.bottom.equalToSuperview().offset(-16)
        }
        titleLabel.snp.makeConstraints { make in
            make.leading.equalTo(posterImageView.snp.trailing).offset(16)
            make.trailing.equalToSuperview().offset(-20)
            make.top.equalToSuperview().offset(16)
        }
        overviewLabel.snp.makeConstraints { make in
            make.leading.equalTo(posterImageView.snp.trailing).offset(16)
            make.trailing.equalToSuperview().offset(-20)
            make.top.equalTo(titleLabel.snp.bottom).offset(6)
        }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(_ movie: CollectionMovie) {
        titleLabel.text = movie.title
        overviewLabel.text = movie.overview
        if let url = URL(string: movie.poster) {
            let targetSize = CGSize(width: 56, height: 80)
            let processor = ResizingImageProcessor(referenceSize: targetSize, mode: .aspectFill)
            posterImageView.kf.setImage(
                with: url,
                options: [.processor(processor), .transition(.fade(0.2)), .cacheOriginalImage]
            )
        } else {
            posterImageView.image = nil
        }
    }
}
