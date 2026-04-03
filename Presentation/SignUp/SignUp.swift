import UIKit
import SnapKit

final class SignUpView: UIView {
    private let accent = UIColor(named: "Accent")
    private let gray = UIColor(named: "Gray")
    private let background = UIColor(named: "Background")
    
    // MARK: - UI
    private let logoImageView: UIImageView = {
        let iv = UIImageView(image: UIImage(named: "Logo"))
        iv.contentMode = .scaleAspectFit
        return iv
    }()
    
    
    private let screenTitleLabel: UILabel = {
        let l = UILabel()
        l.text = "Регистрация"
        l.font = .ibmPlexSansBold(size: 24)
        l.textColor = UIColor(named: "Accent")
        return l
    }()
    
    let loginField = UITextField()
    let emailField = UITextField()
    let nameField = UITextField()
    let passwordField = UITextField()
    let confirmPasswordField = UITextField()
    let birthDateField = PaddedTextField()
    let genderPicker = GenderPickerView()
    let registerButton = UIButton(type: .system)
    let haveAccountButton = UIButton(type: .system)
    
    private let datePicker = UIDatePicker()
    
    private let topStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 16
        stack.distribution = .fill
        stack.alignment = .fill
        return stack
    }()
    
    private let bottomStack: UIStackView = {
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
        setupDatePicker()
        setupTapGesture()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

// MARK: - Setup
private extension SignUpView {
    func setupView() {
        backgroundColor = background

        let logo = UIStackView(arrangedSubviews: [
            logoImageView,
        ])
        logo.axis = .vertical
        logo.alignment = .center
        
        configureTextField(loginField, placeholder: "Логин")
        configureTextField(emailField, placeholder: "Email", keyboard: .emailAddress, contentType: .emailAddress)
        configureTextField(nameField, placeholder: "Имя", contentType: .name)
        configureTextField(passwordField, placeholder: "Пароль", isSecure: true, contentType: .newPassword)
        configureTextField(confirmPasswordField, placeholder: "Подтвердите пароль", isSecure: true, contentType: .newPassword)
        configureTextField(birthDateField, placeholder: "Дата рождения")

        let calendarIV = UIImageView(image: UIImage(named: "Calendar"))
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
        
        genderPicker.snp.makeConstraints { make in
            make.height.equalTo(36)
        }
        
        registerButton.setTitle("Зарегистрироваться", for: .normal)
        registerButton.titleLabel?.font = .ibmPlexSansBold(size: 15)
        registerButton.backgroundColor = .clear
        registerButton.layer.cornerRadius = 4
        registerButton.layer.borderWidth = 1
        registerButton.layer.borderColor = gray?.cgColor
        registerButton.snp.makeConstraints { make in
            make.height.equalTo(44)
        }
        
        haveAccountButton.setTitle("У меня уже есть аккаунт", for: .normal)
        haveAccountButton.setTitleColor(accent, for: .normal)
        haveAccountButton.titleLabel?.font = .ibmPlexSansMedium(size: 16)
        haveAccountButton.backgroundColor = .clear
        
        addSubview(topStack)
        addSubview(bottomStack)
        
        topStack.addArrangedSubview(logo)
        topStack.setCustomSpacing(24, after: logo)
        topStack.addArrangedSubview(screenTitleLabel)
        topStack.setCustomSpacing(20, after: screenTitleLabel)
        topStack.addArrangedSubview(loginField)
        topStack.addArrangedSubview(emailField)
        topStack.addArrangedSubview(nameField)
        topStack.addArrangedSubview(passwordField)
        topStack.addArrangedSubview(confirmPasswordField)
        topStack.addArrangedSubview(birthDateField)
        topStack.addArrangedSubview(genderPicker)
        
        bottomStack.setCustomSpacing(44, after: genderPicker)
        bottomStack.addArrangedSubview(registerButton)
        bottomStack.addArrangedSubview(haveAccountButton)
        
        birthDateField.addTarget(self, action: #selector(editingDidBegin(_:)), for: .editingDidBegin)
    }
    
    func setupConstraints() {
        topStack.snp.makeConstraints { make in
            make.top.equalTo(safeAreaLayoutGuide).offset(5)
            make.leading.equalToSuperview().offset(20)
            make.trailing.equalToSuperview().offset(-20)
        }

        bottomStack.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(20)
            make.trailing.equalToSuperview().offset(-20)
            make.bottom.equalTo(safeAreaLayoutGuide).offset(-20)
        }

        [loginField, emailField, nameField, passwordField, confirmPasswordField, birthDateField].forEach { field in
            field.snp.makeConstraints { make in
                make.height.equalTo(44)
            }
        }
    }
    
    func setupDatePicker() {
        datePicker.datePickerMode = .date
        datePicker.maximumDate = Date()
        datePicker.addTarget(self, action: #selector(dateChanged(_:)), for: .valueChanged)
        birthDateField.inputView = datePicker
        
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        let doneButton = UIBarButtonItem(title: "Готово", style: .plain, target: self, action: #selector(donePressed))
        let flexibleSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        toolbar.setItems([flexibleSpace, doneButton], animated: true)
        birthDateField.inputAccessoryView = toolbar
    }
    
    @objc func donePressed() {
        updateBirthDateText(from: datePicker)
        endEditing(true)
    }
    
    @objc private func dateChanged(_ sender: UIDatePicker) {
        updateBirthDateText(from: sender)
    }
    
    private func updateBirthDateText(from picker: UIDatePicker) {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.locale = Locale(identifier: "ru_RU")
        birthDateField.text = formatter.string(from: picker.date)
        birthDateField.sendActions(for: .editingChanged)
    }
    
    @objc private func calendarTapped() {
        birthDateField.becomeFirstResponder()
    }
    
    func setupTapGesture() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        addGestureRecognizer(tapGesture)
    }

    @objc func dismissKeyboard() {
        endEditing(true)
    }
    
    
    // MARK: - Styling helpers
    func configureTextField(_ tf: UITextField,
                            placeholder: String,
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
        if let contentType { tf.textContentType = contentType }
        
        let leftPadding = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 13))
        tf.leftView = leftPadding
        tf.leftViewMode = .always

        tf.attributedPlaceholder = NSAttributedString(
            string: placeholder,
            attributes: [
                .foregroundColor: gray as Any,
                .font: UIFont.ibmPlexSans(size: 16)
            ]
        )
    }
    
    @objc private func editingDidBegin(_ tf: UITextField) {
        if tf === birthDateField {
            if let text = birthDateField.text, !text.isEmpty {
                let formatter = DateFormatter()
                formatter.dateStyle = .medium
                formatter.locale = Locale(identifier: "ru_RU")
                if let date = formatter.date(from: text) {
                    datePicker.setDate(date, animated: false)
                }
            } else {
                datePicker.setDate(Date(), animated: false)
            }
        }
    }
}




final class PaddedTextField: UITextField {
    var textPadding = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 36)

    override func textRect(forBounds bounds: CGRect) -> CGRect {
        return bounds.inset(by: textPadding)
    }

    override func editingRect(forBounds bounds: CGRect) -> CGRect {
        return bounds.inset(by: textPadding)
    }

    override func placeholderRect(forBounds bounds: CGRect) -> CGRect {
        return bounds.inset(by: textPadding)
    }
}
