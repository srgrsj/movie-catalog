import UIKit
import SnapKit

final class MainView: UIView {
    private let accent = UIColor(named: "Accent")
    private let gray = UIColor(named: "Gray")
    private let background = UIColor(named: "Background")

    
    let scrollView = UIScrollView()
    private let contentView = UIView()

    let bannerImageView: UIImageView = {
        let iv = UIImageView(image: UIImage(named: "Main"))
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        return iv
    }()

    let watchButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("Смотреть", for: .normal)
        b.titleLabel?.font = .ibmPlexSansMedium(size: 16)
        b.backgroundColor = .accent
        b.setTitleColor(.white, for: .normal)
        b.layer.cornerRadius = 4
        return b
    }()

    let favoritesTitleLabel: UILabel = {
        let l = UILabel()
        l.text = "Избранное"
        l.font = .ibmPlexSansBold(size: 24)
        l.textColor = .accent
        return l
    }()

    let favoritesCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = 16
        layout.minimumInteritemSpacing = 16
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .clear
        cv.showsHorizontalScrollIndicator = false
        return cv
    }()

    private let galleryTitleLabel: UILabel = {
        let l = UILabel()
        l.text = "Галерея"
        l.font = .ibmPlexSansBold(size: 24)
        l.textColor = .accent
        return l
    }()

    let galleryTableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .plain)
        tv.separatorStyle = .none
        tv.backgroundColor = .clear
        tv.showsVerticalScrollIndicator = false
        tv.isScrollEnabled = false
        return tv
    }()

    var galleryTableHeight: Constraint?
    
    var favoritesTitleLabelHeight: Constraint?
    var favoritesCollectionViewHeight: Constraint?
    var favoritesTitleLabelTop: Constraint?
    var favoritesCollectionViewTop: Constraint?
    var galleryTitleLabelTopFromFavorites: Constraint?

    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
        setupConstraints()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}


private extension MainView {
    func setupView() {
        backgroundColor = background

        addSubview(scrollView)
        scrollView.addSubview(contentView)

        [bannerImageView, watchButton, favoritesTitleLabel, favoritesCollectionView, galleryTitleLabel, galleryTableView].forEach {
            contentView.addSubview($0)
        }
    }

    func setupConstraints() {
        scrollView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        contentView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalToSuperview()
        }

        bannerImageView.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            make.height.equalTo(320)
            make.width.equalTo(360)
        }

        watchButton.snp.makeConstraints { make in
            make.centerX.equalTo(bannerImageView)
            make.bottom.equalTo(bannerImageView.snp.bottom).offset(-32)
            make.height.equalTo(44)
            make.width.equalTo(160)
        }

        favoritesTitleLabel.snp.makeConstraints { make in
            self.favoritesTitleLabelTop = make.top.equalTo(bannerImageView.snp.bottom).offset(24).constraint
            make.leading.equalToSuperview().offset(20)
            make.trailing.lessThanOrEqualToSuperview().offset(-20)
            self.favoritesTitleLabelHeight = make.height.equalTo(30).constraint
        }

        favoritesCollectionView.snp.makeConstraints { make in
            self.favoritesCollectionViewTop = make.top.equalTo(favoritesTitleLabel.snp.bottom).offset(12).constraint
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            self.favoritesCollectionViewHeight = make.height.equalTo(144).constraint
        }

        galleryTitleLabel.snp.makeConstraints { make in
            self.galleryTitleLabelTopFromFavorites = make.top.equalTo(favoritesCollectionView.snp.bottom).offset(24).priority(.high).constraint
            make.top.equalTo(bannerImageView.snp.bottom).offset(24).priority(.low)
            make.leading.equalToSuperview().offset(20)
            make.trailing.lessThanOrEqualToSuperview().offset(-20)
        }

        galleryTableView.snp.makeConstraints { make in
            make.top.equalTo(galleryTitleLabel.snp.bottom).offset(12)
            make.leading.equalToSuperview()
            make.trailing.equalToSuperview()
            self.galleryTableHeight = make.height.equalTo(0).constraint
            make.bottom.equalToSuperview().offset(-20)
        }
    }
}
