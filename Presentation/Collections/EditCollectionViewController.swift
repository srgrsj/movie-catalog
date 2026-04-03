import UIKit
import SnapKit

final class EditCollectionViewController: UIViewController {
    enum Mode {
        case create
        case edit(UserCollection)
    }

    private let mode: Mode
    private let storage: CollectionsStorageProtocol
    private let onChanged: (UserCollection) -> Void

    private var currentIconName: String = "heart"
    private var editingCollectionId: UUID?

    private let nameField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Название"
        tf.textColor = .white
        tf.font = .ibmPlexSans(size: 16)
        tf.backgroundColor = UIColor(named: "Gray")
        tf.layer.cornerRadius = 6
        tf.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 1))
        tf.leftViewMode = .always
        return tf
    }()

    private let iconPreview: UIImageView = {
        let iv = UIImageView()
        iv.tintColor = .white
        iv.backgroundColor = .accent
        iv.layer.cornerRadius = 36
        iv.contentMode = .center
        iv.clipsToBounds = false
        return iv
    }()

    private let chooseIconButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("Выбрать иконку", for: .normal)
        b.setTitleColor(.white, for: .normal)
        b.titleLabel?.font = .ibmPlexSans(size: 16)
        b.backgroundColor = UIColor(named: "Gray")
        b.layer.cornerRadius = 8
        return b
    }()

    private let saveButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("Сохранить", for: .normal)
        b.setTitleColor(.white, for: .normal)
        b.titleLabel?.font = .ibmPlexSansSemiBold(size: 16)
        b.backgroundColor = .accent
        b.layer.cornerRadius = 8
        return b
    }()

    private let deleteButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("Удалить", for: .normal)
        b.setTitleColor(.white, for: .normal)
        b.titleLabel?.font = .ibmPlexSans(size: 16)
        b.backgroundColor = UIColor(named: "Gray")
        b.layer.cornerRadius = 8
        return b
    }()

    init(mode: Mode, storage: CollectionsStorageProtocol = CollectionsStorage.shared, onChanged: @escaping (UserCollection) -> Void) {
        self.mode = mode
        self.storage = storage
        self.onChanged = onChanged
        super.init(nibName: nil, bundle: nil)

        if case .edit(let c) = mode {
            nameField.text = c.name
            currentIconName = c.iconName
            editingCollectionId = c.id
        }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(named: "Background")
        title = (editingCollectionId == nil) ? "Создать коллекцию" : "Изменить коллекцию"

        setupUI()
        updateIcon()
    }

    private func setupUI() {
        [nameField, iconPreview, chooseIconButton, saveButton, deleteButton].forEach { view.addSubview($0) }

        nameField.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(16)
            make.leading.equalToSuperview().offset(16)
            make.trailing.equalToSuperview().offset(-16)
            make.height.equalTo(44)
        }

        iconPreview.snp.makeConstraints { make in
            make.top.equalTo(nameField.snp.bottom).offset(16)
            make.leading.equalToSuperview().offset(16)
            make.size.equalTo(CGSize(width: 72, height: 72))
        }

        chooseIconButton.snp.makeConstraints { make in
            make.centerY.equalTo(iconPreview)
            make.leading.equalTo(iconPreview.snp.trailing).offset(12)
            make.trailing.equalToSuperview().offset(-16)
            make.height.equalTo(44)
        }

        saveButton.snp.makeConstraints { make in
            make.top.equalTo(iconPreview.snp.bottom).offset(24)
            make.leading.equalToSuperview().offset(16)
            make.trailing.equalToSuperview().offset(-16)
            make.height.equalTo(48)
        }

        deleteButton.snp.makeConstraints { make in
            make.top.equalTo(saveButton.snp.bottom).offset(12)
            make.leading.equalToSuperview().offset(16)
            make.trailing.equalToSuperview().offset(-16)
            make.height.equalTo(44)
        }

        chooseIconButton.addTarget(self, action: #selector(chooseIconTapped), for: .touchUpInside)
        saveButton.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)
        deleteButton.addTarget(self, action: #selector(deleteTapped), for: .touchUpInside)

        deleteButton.isHidden = (editingCollectionId == nil)
    }

    private func updateIcon() {
        iconPreview.image = UIImage(named: currentIconName)
    }
}

private extension EditCollectionViewController {
    @objc func chooseIconTapped() {
        let iconVC = IconSelectionViewController { [weak self] name in
            self?.currentIconName = name
            self?.updateIcon()
        }
        let nav = UINavigationController(rootViewController: iconVC)
        nav.modalPresentationStyle = .formSheet
        present(nav, animated: true)
    }

    @objc func saveTapped() {
        guard let name = nameField.text?.trimmingCharacters(in: .whitespacesAndNewlines), !name.isEmpty else {
            let alert = UIAlertController(title: "Ошибка", message: "Название не должно быть пустым", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
            return
        }

        if let id = editingCollectionId {
            var updated = UserCollection(id: id, name: name, iconName: currentIconName, movies: storage.loadCollections().first(where: { $0.id == id })?.movies ?? [])
            storage.updateCollection(updated)
            onChanged(updated)
        } else {
            let new = UserCollection(id: UUID(), name: name, iconName: currentIconName, movies: [])
            storage.saveCollection(new)
            onChanged(new)
        }
        navigationController?.popViewController(animated: true)
    }

    @objc func deleteTapped() {
        guard let id = editingCollectionId else { return }
        storage.deleteCollection(id: id)
        navigationController?.popViewController(animated: true)
    }
}
