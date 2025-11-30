import SwiftUI
import UIKit

struct TasksRootView: UIViewControllerRepresentable {

    typealias UIViewControllerType = UINavigationController

    func makeUIViewController(context: Context) -> UINavigationController {
        let listVC = TasksListViewController()
        let nav = UINavigationController(rootViewController: listVC)
        return nav
    }

    func updateUIViewController(_ uiViewController: UINavigationController, context: Context) {
    }
}
