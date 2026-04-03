import UIKit

final class SignInViewController: UIViewController {
    private let signInView = SignInView()
    private let viewModel: SignInViewModel

    private var normalBorderColor: CGColor?

    init(viewModel: SignInViewModel = SignInViewModel()) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        self.viewModel = .init()
        super.init(coder: coder)
    }

    override func loadView() {
        view = signInView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Вход"
        normalBorderColor = signInView.loginField.layer.borderColor

        setupActions()
        setupBindings()
        updateLoginButtonState()
    }

    private func setupActions() {
        signInView.registerButton.addTarget(self, action: #selector(registerTapped), for: .touchUpInside)
        signInView.loginButton.addTarget(self, action: #selector(loginTapped), for: .touchUpInside)

        [signInView.loginField, signInView.passwordField].forEach {
            $0.addTarget(self, action: #selector(textFieldChanged), for: .editingChanged)
        }
    }

    private func setupBindings() {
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
                    self.showAlert(title: "Готово", message: "Вход выполнен") {
                        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                           let sceneDelegate = scene.delegate as? SceneDelegate {
                            sceneDelegate.window?.rootViewController = MainTabBarController()
                            sceneDelegate.window?.makeKeyAndVisible()
                        } else {
                            self.navigationController?.setViewControllers([MainTabBarController()], animated: true)
                        }
                    }
                }
            }
        }
    }

    @objc private func registerTapped() {
        navigationController?.pushViewController(SignUpViewController(), animated: true)
    }

    @objc private func textFieldChanged() {
        clearFieldErrors()
        updateLoginButtonState()
    }

    @objc private func loginTapped() {
        clearFieldErrors()

        let login = signInView.loginField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let password = signInView.passwordField.text ?? ""

        var hasError = false
        if login.isEmpty {
            markError(signInView.loginField)
            hasError = true
        }
        if password.isEmpty {
            markError(signInView.passwordField)
            hasError = true
        }
        if hasError { return }

        viewModel.signIn(login: login, password: password)
    }
}

// MARK: - UI helpers
private extension SignInViewController {
    func updateLoginButtonState() {
        let login = signInView.loginField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let password = signInView.passwordField.text ?? ""
        let enabled = !login.isEmpty && !password.isEmpty
        let titleColor = enabled ? UIColor.white : UIColor(named: "Accent")
        signInView.loginButton.setTitleColor(titleColor, for: .normal)
        signInView.loginButton.setTitleColor(titleColor, for: .disabled)
        
        signInView.loginButton.backgroundColor = enabled ? UIColor(named: "Accent") : .clear
    }

    func setLoading(_ loading: Bool) {
        signInView.isUserInteractionEnabled = !loading
        signInView.loginButton.isEnabled = !loading

        if loading {
            let indicator = UIActivityIndicatorView(style: .medium)
            indicator.startAnimating()
            indicator.tag = 999
            signInView.loginButton.setTitle(nil, for: .normal)
            signInView.loginButton.addSubview(indicator)
            indicator.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                indicator.centerXAnchor.constraint(equalTo: signInView.loginButton.centerXAnchor),
                indicator.centerYAnchor.constraint(equalTo: signInView.loginButton.centerYAnchor)
            ])
        } else {
            if let indicator = signInView.loginButton.viewWithTag(999) as? UIActivityIndicatorView {
                indicator.removeFromSuperview()
                signInView.loginButton.setTitle("Войти", for: .normal)
            }
        }
    }

    func clearFieldErrors() {
        [signInView.loginField, signInView.passwordField].forEach { v in
            v.layer.borderColor = normalBorderColor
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
