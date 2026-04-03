import UIKit
import SnapKit

final class SignInView: UIView {
    private let accent = UIColor(named: "Accent")
    private let gray = UIColor(named: "Gray")
    private let background = UIColor(named: "Background")
    
    // MARK: - UI
    private let logoImageView: UIImageView = {
        let iv = UIImageView(image: UIImage(named: "Logo2x"))
        iv.contentMode = .scaleAspectFit
        return iv
    }()
    
    
    
    let loginField = UITextField()
    let passwordField = UITextField()
    let loginButton = UIButton(type: .system)
    let registerButton = UIButton(type: .system)
    
    private let datePicker = UIDatePicker()
    
    private let mainStackView: UIStackView = {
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
        setupTapGesture()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

// MARK: - Setup
private extension SignInView {
    func setupView() {
        backgroundColor = background


        let logo = UIStackView(arrangedSubviews: [logoImageView])
        logo.axis = .vertical
        logo.alignment = .center

        configureTextField(loginField, placeholder: "Логин")
        configureTextField(passwordField, placeholder: "Пароль", isSecure: true, contentType: .password)

        let topStack = UIStackView(arrangedSubviews: [
            logo,
            loginField,
            passwordField
        ])
        topStack.axis = .vertical
        topStack.spacing = 16
        topStack.alignment = .fill

        loginButton.setTitle("Войти", for: .normal)
        loginButton.titleLabel?.font = .ibmPlexSansBold(size: 15)
        loginButton.setTitleColor(accent, for: .normal)
        loginButton.layer.cornerRadius = 4
        loginButton.layer.borderWidth = 1
        loginButton.layer.borderColor = gray?.cgColor
        loginButton.snp.makeConstraints { make in
            make.height.equalTo(44)
        }

        registerButton.setTitle("Регистрация", for: .normal)
        registerButton.setTitleColor(accent, for: .normal)
        registerButton.titleLabel?.font = .ibmPlexSansMedium(size: 16)
        registerButton.backgroundColor = .clear

        let bottomStack = UIStackView(arrangedSubviews: [
            loginButton,
            registerButton
        ])
        bottomStack.axis = .vertical
        bottomStack.spacing = 12
        bottomStack.alignment = .fill

        addSubview(topStack)
        addSubview(bottomStack)
        
        topStack.setCustomSpacing(64, after: logo)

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

        [loginField, passwordField].forEach { field in
            field.snp.makeConstraints { make in
                make.height.equalTo(44)
            }
        }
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

}
