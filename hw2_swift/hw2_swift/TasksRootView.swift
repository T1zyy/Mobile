import SwiftUI
import UIKit

struct TasksRootView: UIViewControllerRepresentable {

    typealias UIViewControllerType = RootTabBarController

    func makeUIViewController(context: Context) -> RootTabBarController {
        return RootTabBarController()
    }

    func updateUIViewController(_ uiViewController: RootTabBarController, context: Context) {
    }
}
