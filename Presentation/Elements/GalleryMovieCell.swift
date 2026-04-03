import UIKit
import SnapKit
import Kingfisher

final class GalleryMovieCell: UITableViewCell {
    static let identifier = "GalleryMovieCell"
    
    private let posterImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.backgroundColor = UIColor(named: "Gray")
        return iv
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 24, weight: .bold)
        label.textColor = .white
        label.numberOfLines = 2
        label.lineBreakMode = .byTruncatingTail
        return label
    }()
    
    private let yearCountryLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 18)
        label.textColor = UIColor(named: "Gray")
        return label
    }()
    
    private let genreLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 18)
        label.textColor = UIColor(named: "Gray")
        return label
    }()
    
    private let rating = RatingView()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) not implemented")
    }
    
    private func setupUI() {
        selectionStyle = .none
        backgroundColor = .clear
        
        contentView.addSubview(posterImageView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(yearCountryLabel)
        contentView.addSubview(genreLabel)
        contentView.addSubview(rating)
        
        posterImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(20)
            make.top.equalToSuperview().offset(16)
            make.width.equalTo(100)
            make.height.equalTo(144)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.leading.equalTo(posterImageView.snp.trailing).offset(16)
            make.trailing.equalToSuperview().offset(-20)
            make.top.equalToSuperview().offset(16)
        }
        
        yearCountryLabel.snp.makeConstraints { make in
            make.leading.equalTo(posterImageView.snp.trailing).offset(16)
            make.trailing.equalToSuperview().offset(-20)
            make.top.equalTo(titleLabel.snp.bottom).offset(4)
            make.bottom.lessThanOrEqualToSuperview().offset(-16)
        }
        
        genreLabel.snp.makeConstraints { make in
            make.leading.equalTo(posterImageView.snp.trailing).offset(16)
            make.trailing.equalToSuperview().offset(-20)
            make.top.equalTo(yearCountryLabel.snp.bottom).offset(4)
            make.bottom.lessThanOrEqualToSuperview().offset(-16)
        }
        
        rating.snp.makeConstraints { make in
            make.width.equalTo(56)
            make.height.equalTo(28)
            make.leading.equalTo(posterImageView.snp.trailing).offset(16)
            make.bottom.equalTo(posterImageView.snp.bottom)
        }
    
    }
    
    func configure(with movie: MovieElementModel) {
        titleLabel.text = movie.name
        let country = movie.country ?? ""
        yearCountryLabel.text = "\(movie.year) • \(country)"
        let genres = movie.genres?
            .compactMap { $0.name }
            .joined(separator: ", ")
            ?? ""
        genreLabel.text = genres
        
        var score = 0.0

        let ratings = movie.reviews?.compactMap { Double($0.rating) } ?? []
        if !ratings.isEmpty {
            score = ratings.reduce(0, +) / Double(ratings.count)
        }
        rating.value = score
        
        
        if let urlString = movie.poster, let url = URL(string: urlString) {
            let targetSize = CGSize(width: 100, height: 144)
            let processor = ResizingImageProcessor(referenceSize: targetSize, mode: .aspectFill)
            posterImageView.kf.setImage(
                with: url,
                placeholder: nil,
                options: [
                    .processor(processor),
                    .transition(.fade(0.2)),
                    .cacheOriginalImage
                ]
            )
        } else {
            posterImageView.image = nil
        }
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        posterImageView.kf.cancelDownloadTask()
        posterImageView.image = nil
        titleLabel.text = nil
        yearCountryLabel.text = nil
    }
}

