import UIKit

final class RootTabBarController: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()

        let newsVC = NewsViewController()
        newsVC.tabBarItem = UITabBarItem(title: "Новости", image: UIImage(systemName: "newspaper"), tag: 0)

        let tasksVC = TasksListViewController()
        let tasksNav = UINavigationController(rootViewController: tasksVC)
        tasksNav.tabBarItem = UITabBarItem(title: "Задачи", image: UIImage(systemName: "checklist"), tag: 1)

        let recordsVC = RecordsViewController()
        recordsVC.tabBarItem = UITabBarItem(title: "Записи", image: UIImage(systemName: "note.text"), tag: 2)

        viewControllers = [newsVC, tasksNav, recordsVC]
    }
}
