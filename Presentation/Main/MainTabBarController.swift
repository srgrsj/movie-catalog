import UIKit

final class MainTabBarController: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()
        setupViewControllers()
        configureAppearance()
    }

    private func setupViewControllers() {
        let homeVC = MainViewController()
        let homeNav = UINavigationController(rootViewController: homeVC)
        homeNav.tabBarItem = UITabBarItem(title: "Главное",
                                          image: UIImage(named: "Main")?.withRenderingMode(.alwaysTemplate),
                                          selectedImage: UIImage(named: "Main")?.withRenderingMode(.alwaysTemplate))

        let collectionsVC = CollectionsViewController()
        let collectionsNav = UINavigationController(rootViewController: collectionsVC)
        collectionsNav.tabBarItem = UITabBarItem(title: "Коллекции",
                                                 image: UIImage(named: "Collections")?.withRenderingMode(.alwaysTemplate),
                                                 selectedImage: UIImage(named: "Collections")?.withRenderingMode(.alwaysTemplate))

        let profileVC = ProfileViewController()
        let profileNav = UINavigationController(rootViewController: profileVC)
        profileNav.tabBarItem = UITabBarItem(title: "Профиль",
                                             image: UIImage(named: "Profile")?.withRenderingMode(.alwaysTemplate),
                                             selectedImage: UIImage(named: "Profile")?.withRenderingMode(.alwaysTemplate))

        viewControllers = [homeNav, collectionsNav, profileNav]
    }

    private func configureAppearance() {
        let selectedColor = UIColor(named: "Accent")
        let unselectedColor = UIColor(named: "Gray")
        let backgroundColor = UIColor(named: "Background")

        tabBar.tintColor = selectedColor
        tabBar.unselectedItemTintColor = unselectedColor
        tabBar.isTranslucent = false

        if #available(iOS 15.0, *) {
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = backgroundColor

            let stacked = appearance.stackedLayoutAppearance
            stacked.normal.iconColor = unselectedColor
            stacked.normal.titleTextAttributes = [.foregroundColor: unselectedColor as Any]
            stacked.selected.iconColor = selectedColor
            stacked.selected.titleTextAttributes = [.foregroundColor: selectedColor as Any]

            let inline = appearance.inlineLayoutAppearance
            inline.normal.iconColor = unselectedColor
            inline.normal.titleTextAttributes = [.foregroundColor: unselectedColor as Any]
            inline.selected.iconColor = selectedColor
            inline.selected.titleTextAttributes = [.foregroundColor: selectedColor as Any]

            let compact = appearance.compactInlineLayoutAppearance
            compact.normal.iconColor = unselectedColor
            compact.normal.titleTextAttributes = [.foregroundColor: unselectedColor as Any]
            compact.selected.iconColor = selectedColor
            compact.selected.titleTextAttributes = [.foregroundColor: selectedColor as Any]

            tabBar.standardAppearance = appearance
            tabBar.scrollEdgeAppearance = appearance
        } else {
            tabBar.barTintColor = backgroundColor
            UITabBarItem.appearance().setTitleTextAttributes([.foregroundColor: unselectedColor as Any], for: .normal)
            UITabBarItem.appearance().setTitleTextAttributes([.foregroundColor: selectedColor as Any], for: .selected)
        }
    }
}
