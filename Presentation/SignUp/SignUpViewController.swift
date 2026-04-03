import UIKit

final class SignUpViewController: UIViewController {
    // MARK: - UI
    private let signUpView = SignUpView()

    private let viewModel: SignUpViewModel

    private var normalBorderColor: CGColor?

    init(viewModel: SignUpViewModel = .init()) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        self.viewModel = .init()
        super.init(coder: coder)
    }

    // MARK: - Lifecycle
    override func loadView() {
        view = signUpView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        normalBorderColor = signUpView.loginField.layer.borderColor
        setupBindings()
        setupActions()
        updateRegisterButtonState()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if navigationController?.viewControllers.count == 1 {
            navigationController?.setNavigationBarHidden(true, animated: animated)
        }
    }

    // MARK: - Setup
    private func setupActions() {
        signUpView.haveAccountButton.addTarget(self, action: #selector(haveAccountTapped), for: .touchUpInside)
        signUpView.registerButton.addTarget(self, action: #selector(registerTapped), for: .touchUpInside)

        [
            signUpView.loginField,
            signUpView.emailField,
            signUpView.nameField,
            signUpView.passwordField,
            signUpView.confirmPasswordField,
            signUpView.birthDateField
        ].forEach {
            $0.addTarget(self, action: #selector(textFieldChanged), for: .editingChanged)
        }
    }

    private func setupBindings() {
        // MARK: - ViewModel bindings
        viewModel.setStateChangeHandler { [weak self] change in
            DispatchQueue.main.async {
                guard let self else { return }
                
                switch change {
                case .loadingChanged(let loading):
                    self.setLoading(loading)
                    
                case .error(let message):
                    if let message = message {
                        self.showAlert(title: "Ошибка", message: message)
                    }
                    
                case .success:
                    self.showAlert(title: "Готово", message: "Регистрация прошла успешно") {
                        if self.navigationController?.viewControllers.count == 1 {
                            let signInVC = SignInViewController()
                            self.navigationController?.pushViewController(signInVC, animated: true)
                            self.navigationController?.setNavigationBarHidden(false, animated: true)
                        } else {
                            self.navigationController?.popViewController(animated: true)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Actions
    @objc private func haveAccountTapped() {
        let signInVC = SignInViewController()
        navigationController?.pushViewController(signInVC, animated: true)
        navigationController?.setNavigationBarHidden(false, animated: true)
    }

    @objc private func textFieldChanged() {
        clearFieldErrors()
        updateRegisterButtonState()
    }

    @objc private func registerTapped() {
        clearFieldErrors()
        let (payload, errors) = buildAndValidatePayload()

        guard errors.isEmpty, let payload else {
            applyErrors(errors)
            showAlert(title: "Ошибка", message: errors.first?.message ?? "Проверьте корректность данных")
            return
        }

        viewModel.signUp(payload: payload)
    }
}

// MARK: - Валидация формы
private extension SignUpViewController {
    struct FieldError {
        enum Field { case login, email, name, password, confirmPassword, birthDate, gender }
        let field: Field
        let message: String
    }

    func buildAndValidatePayload() -> (SignUpPayload?, [FieldError]) {
        let login = signUpView.loginField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let email = signUpView.emailField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let name = signUpView.nameField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let password = signUpView.passwordField.text ?? ""
        let confirmPassword = signUpView.confirmPasswordField.text ?? ""
        let birthDateText = signUpView.birthDateField.text ?? ""

        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.locale = Locale(identifier: "ru_RU")
        let birthDate = formatter.date(from: birthDateText)

        let gender = signUpView.genderPicker.selectedGender

        var errors: [FieldError] = []

        if login.isEmpty {
            errors.append(.init(field: .login, message: "Укажите логин"))
        } else if login.count < 6 {
            errors.append(.init(field: .login, message: "Логин должен содержать минимум 6 символов"))
        }

        if email.isEmpty {
            errors.append(.init(field: .email, message: "Укажите email"))
        } else if !isValidEmail(email) {
            errors.append(.init(field: .email, message: "Некорректный email"))
        }

        if name.isEmpty {
            errors.append(.init(field: .name, message: "Укажите имя"))
        }

        if password.isEmpty {
            errors.append(.init(field: .password, message: "Укажите пароль"))
        } else if password.count < 6 {
            errors.append(.init(field: .password, message: "Пароль должен содержать минимум 6 символов"))
        }

        if confirmPassword != password {
            errors.append(.init(field: .confirmPassword, message: "Пароли не совпадают"))
        }

        if birthDate == nil {
            errors.append(.init(field: .birthDate, message: "Укажите дату рождения"))
        }

        if gender == nil || gender?.isEmpty == true {
            errors.append(.init(field: .gender, message: "Выберите пол"))
        }

        if !errors.isEmpty {
            return (nil, errors)
        }

        let payload = SignUpPayload(
            userName: login,
            name: name,
            password: password,
            email: email,
            birthDate: birthDate!,
            gender: (gender == "male") ? 1 : 0
        )

        return (payload, [])
    }

    func isValidEmail(_ email: String) -> Bool {
        let regex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}"
        return NSPredicate(format: "SELF MATCHES %@", regex).evaluate(with: email)
    }
}

// MARK: - UI helpers
private extension SignUpViewController {
    func setLoading(_ loading: Bool) {
        signUpView.isUserInteractionEnabled = !loading
        signUpView.registerButton.isEnabled = !loading

        if loading {
            let indicator = UIActivityIndicatorView(style: .medium)
            indicator.startAnimating()
            indicator.tag = 999
            signUpView.registerButton.setTitle(nil, for: .normal)
            signUpView.registerButton.addSubview(indicator)
            indicator.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                indicator.centerXAnchor.constraint(equalTo: signUpView.registerButton.centerXAnchor),
                indicator.centerYAnchor.constraint(equalTo: signUpView.registerButton.centerYAnchor)
            ])
        } else {
            if let indicator = signUpView.registerButton.viewWithTag(999) as? UIActivityIndicatorView {
                indicator.removeFromSuperview()
                signUpView.registerButton.setTitle("Зарегистрироваться", for: .normal)
            }
        }
    }

    func updateRegisterButtonState() {
        let fields = [
            signUpView.loginField.text,
            signUpView.emailField.text,
            signUpView.nameField.text,
            signUpView.passwordField.text,
            signUpView.confirmPasswordField.text,
            signUpView.birthDateField.text
        ]
        let allFilled = fields.allSatisfy { !($0?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true) }
        
        signUpView.registerButton.isEnabled = allFilled
        
        let titleColor = allFilled ? UIColor.white : UIColor(named: "Accent")
        signUpView.registerButton.setTitleColor(titleColor, for: .normal)
        signUpView.registerButton.setTitleColor(titleColor, for: .disabled)
        
        signUpView.registerButton.backgroundColor = allFilled ? UIColor(named: "Accent") : .clear
    }

    func clearFieldErrors() {
        let fields: [UIView] = [
            signUpView.loginField,
            signUpView.emailField,
            signUpView.nameField,
            signUpView.passwordField,
            signUpView.confirmPasswordField,
            signUpView.birthDateField,
            signUpView.genderPicker
        ]
        for v in fields {
            v.layer.borderColor = normalBorderColor
        }
    }

    func applyErrors(_ errors: [FieldError]) {
        for err in errors {
            switch err.field {
            case .login: markError(signUpView.loginField)
            case .email: markError(signUpView.emailField)
            case .name: markError(signUpView.nameField)
            case .password: markError(signUpView.passwordField)
            case .confirmPassword: markError(signUpView.confirmPasswordField)
            case .birthDate: markError(signUpView.birthDateField)
            case .gender: markError(signUpView.genderPicker)
            }
        }
    }

    func markError(_ view: UIView) {
        view.layer.borderWidth = max(view.layer.borderWidth, 1)
        view.layer.borderColor = UIColor.systemRed.cgColor
        let anim = CAKeyframeAnimation(keyPath: "transform.translation.x")
        anim.values = [-6, 6, -4, 4, -2, 2, 0]
        anim.duration = 0.3
        view.layer.add(anim, forKey: "shake")
    }

    func showAlert(title: String, message: String, onOk: (() -> Void)? = nil) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in onOk?() })
        present(alert, animated: true)
    }
}
