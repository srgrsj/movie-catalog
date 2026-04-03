import UIKit
import SnapKit

final class IconSelectionViewController: UIViewController {
    private let onSelect: (String) -> Void

    private let icons: [String] = [
        "heart","book","sber","clock",
        "cloud","cup","compas","dollar",
        "lightning","ball","ear","medal",
        "dampbell","star","movie","flame",
        "chemisrty","flower","heartbreake","smile",
        "sad","study","key","lamp",
        "medicine","moon","note","beaten",
        "plane","rocket","snow","syringe",
        "sun","inyan","male","female"
    ]

    private let collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.sectionInset = UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)
        layout.minimumLineSpacing = 16
        layout.minimumInteritemSpacing = 16
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = UIColor(named: "Background")
        return cv
    }()

    init(onSelect: @escaping (String) -> Void) {
        self.onSelect = onSelect
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(named: "Background")
        title = "Выбрать иконку"
        navigationItem.leftBarButtonItem = UIBarButtonItem(barButtonSystemItem: .cancel, target: self, action: #selector(close))
        navigationItem.leftBarButtonItem?.tintColor = .accent

        view.addSubview(collectionView)
        collectionView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(IconCell.self, forCellWithReuseIdentifier: IconCell.identifier)
    }

    @objc private func close() { dismiss(animated: true) }
}

extension IconSelectionViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { icons.count }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: IconCell.identifier, for: indexPath) as! IconCell
        cell.configure(iconName: icons[indexPath.item])
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let side: CGFloat = 74
        return CGSize(width: side, height: side)
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        onSelect(icons[indexPath.item])
        dismiss(animated: true)
    }
}

private final class IconCell: UICollectionViewCell {
    static let identifier = "IconCell"

    private let circle: UIView = {
        let v = UIView()
        v.backgroundColor = .accent
        v.layer.cornerRadius = 37
        return v
    }()

    private let imageView: UIImageView = {
        let iv = UIImageView()
        iv.tintColor = .white
        iv.contentMode = .scaleAspectFit
        return iv
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.addSubview(circle)
        circle.addSubview(imageView)
        circle.snp.makeConstraints { make in make.edges.equalToSuperview() }
        imageView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.size.equalTo(CGSize(width: 28, height: 28))
        }
        backgroundColor = .clear
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(iconName: String) {
        imageView.image = UIImage(named: iconName)
    }
}
