import UIKit
import SnapKit

final class ProfileView: UIView {
    private let accent = UIColor(named: "Accent")
    private let gray = UIColor(named: "Gray")
    private let background = UIColor(named: "Background")
    
    private let profileImageView: UIImageView = {
        let iv = UIImageView(image: UIImage(named: "Avatar"))
        return iv
    }()
    
    private let profileNameLabel: UILabel = {
        let l = UILabel()
        l.text = "Тест"
        l.font = .ibmPlexSansBold(size: 24)
        l.textColor = .white
        l.textAlignment = .left
        return l
    }()
    
    private let emailLabel = UILabel()
    let emailField = UITextField()
    
    private let avatarUrlLabel = UILabel()
    let avatarUrlField = UITextField()
    
    private let nameLabel = UILabel()
    let nameField = UITextField()
    
    private let birthDateLabel = UILabel()
    let birthDateField = PaddedTextField()
    
    private let genderPickerLabel = UILabel()
    let genderPicker = GenderPickerView()
    
    let logoutButton = UIButton(type: .system)
    
    private let datePicker = UIDatePicker()
    
    private let scrollView = UIScrollView()
    
    private let contentStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 16
        stack.distribution = .fill
        stack.alignment = .fill
        return stack
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
        setupConstraints()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func applyProfile(_ profile: ProfileModel) {
        if let nick = profile.nickName, !nick.isEmpty {
            profileNameLabel.text = nick
        } else {
            profileNameLabel.text = profile.name
        }

        if let link = profile.avatarLink, let url = URL(string: link) {
            loadImage(from: url)
            avatarUrlField.text = link
        } else {
            avatarUrlField.text = ""
        }

        emailField.text = profile.email
        nameField.text = profile.name

        datePicker.setDate(profile.birthDate, animated: false)
        updateBirthDateText(from: datePicker)

        switch profile.gender {
        case .male:
            genderPicker.selectedGender = "male"
        case .female:
            genderPicker.selectedGender = "female"
        }
    }

    private func loadImage(from url: URL) {
        let task = URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            guard let self, let data, let image = UIImage(data: data) else { return }
            DispatchQueue.main.async {
                self.profileImageView.image = image
            }
        }
        task.resume()
    }
}

private extension ProfileView {
    func setupView() {
        backgroundColor = background
        
        addSubview(scrollView)
        scrollView.addSubview(contentStack)
        
        let profileHeader = UIStackView(arrangedSubviews: [
            profileImageView,
            profileNameLabel
        ])
        profileHeader.axis = .horizontal
        profileHeader.spacing = 16
        profileHeader.alignment = .center
        
        configureFieldLabel(emailLabel, text: "E-mail")
        configureFieldLabel(avatarUrlLabel, text: "Ссылка на аватарку")
        configureFieldLabel(nameLabel, text: "Имя")
        configureFieldLabel(birthDateLabel, text: "Дата рождения")
        configureFieldLabel(genderPickerLabel, text: "Пол")
        
        configureTextField(emailField, text: "test@example.com", keyboard: .emailAddress)
        configureTextField(avatarUrlField, text: "link", keyboard: .URL)
        configureTextField(nameField, text: "123")
        configureTextField(birthDateField, text: "01.01.2022")
        
        let calendarIV = UIImageView(image: UIImage(systemName: "calendar"))
        calendarIV.tintColor = gray
        calendarIV.contentMode = .scaleAspectFit

        let calendarContainer = UIView()
        calendarContainer.addSubview(calendarIV)

        calendarIV.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.trailing.equalToSuperview().offset(-18.25)
            make.size.equalTo(15)
        }
        
        calendarContainer.frame = CGRect(x: 0, y: 0, width: 36, height: 44)
        calendarContainer.isUserInteractionEnabled = true
        let tap = UITapGestureRecognizer(target: self, action: #selector(calendarTapped))
        calendarContainer.addGestureRecognizer(tap)

        birthDateField.rightView = calendarContainer
        birthDateField.rightViewMode = .always
        
        logoutButton.setTitle("Выйти из аккаунта", for: .normal)
        logoutButton.setTitleColor(accent, for: .normal)
        logoutButton.titleLabel?.font = .ibmPlexSans(size: 16)
        
        let emailContainer = UIStackView(arrangedSubviews: [emailLabel, emailField])
        emailContainer.axis = .vertical
        emailContainer.spacing = 8
        
        let avatarUrlContainer = UIStackView(arrangedSubviews: [avatarUrlLabel, avatarUrlField])
        avatarUrlContainer.axis = .vertical
        avatarUrlContainer.spacing = 8
        
        let nameContainer = UIStackView(arrangedSubviews: [nameLabel, nameField])
        nameContainer.axis = .vertical
        nameContainer.spacing = 8
        
        let birthDateContainer = UIStackView(arrangedSubviews: [birthDateLabel, birthDateField])
        birthDateContainer.axis = .vertical
        birthDateContainer.spacing = 8
        
        let genderContainer = UIStackView(arrangedSubviews: [genderPickerLabel, genderPicker])
        genderContainer.axis = .vertical
        genderContainer.spacing = 8
        
        contentStack.addArrangedSubview(profileHeader)
        contentStack.setCustomSpacing(24, after: profileHeader)
        contentStack.addArrangedSubview(emailContainer)
        contentStack.addArrangedSubview(avatarUrlContainer)
        contentStack.addArrangedSubview(nameContainer)
        contentStack.addArrangedSubview(birthDateContainer)
        contentStack.addArrangedSubview(genderContainer)
        contentStack.setCustomSpacing(32, after: genderContainer)
        contentStack.addArrangedSubview(logoutButton)
        
        scrollView.showsVerticalScrollIndicator = false
        scrollView.showsHorizontalScrollIndicator = false
    }
    
    func setupConstraints() {
        scrollView.snp.makeConstraints { make in
            make.edges.equalTo(safeAreaLayoutGuide)
        }
        
        contentStack.snp.makeConstraints { make in
            make.top.leading.trailing.bottom.equalToSuperview()
            make.width.equalTo(scrollView)
        }
        
        profileImageView.snp.makeConstraints { make in
            make.width.height.equalTo(88)
        }
        
        [emailField, avatarUrlField, nameField, birthDateField].forEach { field in
            field.snp.makeConstraints { make in
                make.height.equalTo(44)
            }
        }
        
        genderPicker.snp.makeConstraints { make in
            make.height.equalTo(36)
        }
    }
    
    @objc private func dateChanged(_ sender: UIDatePicker) {
        updateBirthDateText(from: sender)
    }
    
    private func updateBirthDateText(from picker: UIDatePicker) {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM.yyyy"
        birthDateField.text = formatter.string(from: picker.date)
        birthDateField.textColor = accent
    }
    
    @objc private func calendarTapped() {
        birthDateField.becomeFirstResponder()
    }
    
    func configureFieldLabel(_ label: UILabel, text: String) {
        label.text = text
        label.font = .ibmPlexSansBold(size: 18)
        label.textColor = gray
    }
    
    func configureTextField(_ tf: UITextField,
                            text: String,
                            keyboard: UIKeyboardType = .default,
                            isSecure: Bool = false,
                            contentType: UITextContentType? = nil) {
        tf.borderStyle = .none
        tf.backgroundColor = .clear
        tf.textColor = accent
        tf.font = .ibmPlexSans(size: 16)
        tf.keyboardType = keyboard
        tf.isSecureTextEntry = isSecure
        tf.layer.cornerRadius = 8
        tf.layer.borderWidth = 1
        tf.layer.borderColor = gray?.cgColor
        tf.autocorrectionType = .no
        tf.isUserInteractionEnabled = false
        if let contentType { tf.textContentType = contentType }
        
        let leftPadding = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 13))
        tf.leftView = leftPadding
        tf.leftViewMode = .always
        
        tf.attributedText = NSAttributedString(
            string: text,
            attributes: [.font: UIFont.ibmPlexSans(size: 16)]
        )
    }
}
