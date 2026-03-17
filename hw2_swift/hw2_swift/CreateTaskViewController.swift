import UIKit

final class CreateTaskViewController: UIViewController {

    var onSave: ((Task) -> Void)?

    private let titleField = UITextField()
    private let detailsField = UITextField()
    private let priorityControl = UISegmentedControl(items: ["1", "2", "3"])
    private let flagSwitch = UISwitch()
    private let dueDateSwitch = UISwitch()
    private let dueDatePicker = UIDatePicker()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Новая задача"

        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Сохранить",
            style: .done,
            target: self,
            action: #selector(saveTapped)
        )

        setupUI()
    }

    private func setupUI() {
        titleField.placeholder = "Название задачи *"
        titleField.borderStyle = .roundedRect

        detailsField.placeholder = "Описание"
        detailsField.borderStyle = .roundedRect

        priorityControl.selectedSegmentIndex = 1
        dueDatePicker.datePickerMode = .dateAndTime
        dueDatePicker.preferredDatePickerStyle = .wheels
        dueDatePicker.isHidden = true

        let flagLabel = UILabel()
        flagLabel.text = "Флаг ❗️"

        let flagRow = UIStackView(arrangedSubviews: [flagLabel, flagSwitch])
        flagRow.axis = .horizontal
        flagRow.alignment = .center
        flagRow.distribution = .equalSpacing

        let dueDateLabel = UILabel()
        dueDateLabel.text = "Дата завершения"
        let dueDateRow = UIStackView(arrangedSubviews: [dueDateLabel, dueDateSwitch])
        dueDateRow.axis = .horizontal
        dueDateRow.alignment = .center
        dueDateRow.distribution = .equalSpacing

        dueDateSwitch.addTarget(self, action: #selector(dueDateSwitchChanged), for: .valueChanged)

        let stack = UIStackView(arrangedSubviews: [
            titleField,
            detailsField,
            priorityControl,
            flagRow,
            dueDateRow,
            dueDatePicker
        ])
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16)
        ])
    }

    @objc private func dueDateSwitchChanged() {
        dueDatePicker.isHidden = !dueDateSwitch.isOn
    }

    @objc private func saveTapped() {
        let trimmedTitle = titleField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        guard !trimmedTitle.isEmpty else {
            let alert = UIAlertController(
                title: "Ошибка",
                message: "Введите название задачи",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "Ок", style: .default))
            present(alert, animated: true)
            return
        }

        let trimmedDetails = detailsField.text?.trimmingCharacters(in: .whitespacesAndNewlines)
        let priority = priorityControl.selectedSegmentIndex + 1
        let dueDate = dueDateSwitch.isOn ? dueDatePicker.date : nil

        let task = Task(
            id: UUID(),
            title: trimmedTitle,
            details: (trimmedDetails?.isEmpty == true) ? nil : trimmedDetails,
            priority: priority,
            isFlagged: flagSwitch.isOn,
            dueDate: dueDate,
            isDone: false
        )

        onSave?(task)
        navigationController?.popViewController(animated: true)
    }
}
