import UIKit

final class NewsViewController: UIViewController {

    private let tableView = UITableView(frame: .zero, style: .plain)
    private let loader = UIActivityIndicatorView(style: .large)
    private let repository = NewsRepository()
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter
    }()

    private var items: [NewsItem] = []
    private var refreshTimer: Timer?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Новости"
        setupTableView()
        setupLoader()
        loadCached()
        fetchNews()
        scheduleRefresh()
    }

    deinit {
        refreshTimer?.invalidate()
    }

    private func setupTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self
        tableView.register(NewsCell.self, forCellReuseIdentifier: "NewsCell")
        tableView.tableFooterView = UIView()

        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func setupLoader() {
        loader.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(loader)
        NSLayoutConstraint.activate([
            loader.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loader.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    private func loadCached() {
        if let cached = repository.loadCached() {
            items = cached
            tableView.reloadData()
        }
    }

    private func fetchNews() {
        if items.isEmpty {
            loader.startAnimating()
        }
        repository.fetchRemote { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let fresh):
                    self?.items = fresh
                case .failure:
                    break
                }
                self?.loader.stopAnimating()
                self?.tableView.reloadData()
            }
        }
    }

    private func scheduleRefresh() {
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 120, repeats: true) { [weak self] _ in
            self?.fetchNews()
        }
    }
}

extension NewsViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if items.isEmpty {
            let label = UILabel()
            label.text = "Нет новостей"
            label.textAlignment = .center
            label.textColor = .secondaryLabel
            tableView.backgroundView = label
        } else {
            tableView.backgroundView = nil
        }
        return items.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: "NewsCell",
            for: indexPath
        ) as? NewsCell else {
            return UITableViewCell()
        }
        cell.configure(with: items[indexPath.row], formatter: dateFormatter)
        return cell
    }
}
