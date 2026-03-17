import UIKit

final class TasksListViewController: UIViewController {

    private let tableView = UITableView(frame: .zero, style: .plain)

    private var tasks: [Task] = [] {
        didSet {
            tasks.sort {
                if $0.priority != $1.priority {
                    return $0.priority > $1.priority
                }
                if $0.isDone != $1.isDone {
                    return $0.isDone == false
                }
                return $0.title < $1.title
            }
        }
    }

    private let priorities = [3, 2, 1]

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Задачи"

        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .add,
            target: self,
            action: #selector(addTapped)
        )

        setupTableView()
    }

    private func setupTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(TaskCell.self, forCellReuseIdentifier: "TaskCell")
        tableView.tableFooterView = UIView()

        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    @objc private func addTapped() {
        let createVC = CreateTaskViewController()
        createVC.onSave = { [weak self] task in
            self?.tasks.append(task)
            self?.tableView.reloadData()
        }
        navigationController?.pushViewController(createVC, animated: true)
    }
}

extension TasksListViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView,
                   numberOfRowsInSection section: Int) -> Int {
        if tasks.isEmpty {
            let label = UILabel()
            label.text = "Пока нет задач 👀"
            label.textAlignment = .center
            label.textColor = .secondaryLabel
            tableView.backgroundView = label
        } else {
            tableView.backgroundView = nil
        }
        let priority = priorities[section]
        return tasks.filter { $0.priority == priority }.count
    }

    func numberOfSections(in tableView: UITableView) -> Int {
        return priorities.count
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        let priority = priorities[section]
        let title: String
        switch priority {
        case 3:
            title = "Приоритет: высокий"
        case 2:
            title = "Приоритет: средний"
        default:
            title = "Приоритет: низкий"
        }
        return tasks.contains { $0.priority == priority } ? title : nil
    }

    func tableView(_ tableView: UITableView,
                   cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: "TaskCell",
            for: indexPath
        ) as? TaskCell else {
            return UITableViewCell()
        }
        let task = taskForIndexPath(indexPath)
        cell.configure(with: task)
        cell.onToggleDone = { [weak self] in
            self?.toggleDone(task: task)
        }
        return cell
    }
}

extension TasksListViewController: UITableViewDelegate { }

private extension TasksListViewController {
    func taskForIndexPath(_ indexPath: IndexPath) -> Task {
        let priority = priorities[indexPath.section]
        let items = tasks.filter { $0.priority == priority }
        return items[indexPath.row]
    }

    func toggleDone(task: Task) {
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            let updated = Task(
                id: task.id,
                title: task.title,
                details: task.details,
                priority: task.priority,
                isFlagged: task.isFlagged,
                dueDate: task.dueDate,
                isDone: !task.isDone
            )
            tasks[index] = updated
            tableView.reloadData()
        }
    }
}
