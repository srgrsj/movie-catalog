import UIKit

final class ProfileViewController: UIViewController {
    private let profileView = ProfileView()
    private let viewModel: ProfileViewModel

    init(viewModel: ProfileViewModel = ProfileViewModel()) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        self.viewModel = ProfileViewModel()
        super.init(coder: coder)
    }

    override func loadView() {
        view = profileView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupBindings()
        setupActions()
        viewModel.loadProfile()
    }

    @objc private func haveAccountTapped() {
        navigationController?.popViewController(animated: true)
    }

}

private extension ProfileViewController {
    func setupBindings() {
        viewModel.setStateChangeHandler { [weak self] change in
            DispatchQueue.main.async {
                guard let self else { return }
                
                switch change {
                case .loadingChanged:
                    break
                    
                case .profileUpdated(let profile):
                    if let profile = profile {
                        self.profileView.applyProfile(profile)
                    }
                    
                case .error(let message):
                    if let message = message {
                        self.showAlert(title: "Ошибка", message: message)
                    }
                    
                case .didLogout:
                    let signUpVC = SignUpViewController()
                    let navigationController = UINavigationController(rootViewController: signUpVC)
                    
                    if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                       let sceneDelegate = scene.delegate as? SceneDelegate {
                        sceneDelegate.window?.rootViewController = navigationController
                        sceneDelegate.window?.makeKeyAndVisible()
                    }
                }
            }
        }
    }

    func setupActions() {
        profileView.logoutButton.addTarget(self, action: #selector(logoutTapped), for: .touchUpInside)
    }

    @objc func logoutTapped() {
        viewModel.logout()
    }

    func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
