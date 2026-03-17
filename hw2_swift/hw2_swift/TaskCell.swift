import UIKit

final class TaskCell: UITableViewCell {

    private let titleLabel = UILabel()
    private let detailsLabel = UILabel()
    private let dueDateLabel = UILabel()
    private let priorityStack = UIStackView()
    private let flagLabel = UILabel()
    private let doneButton = UIButton(type: .system)

    var onToggleDone: (() -> Void)?

    override init(style: UITableViewCell.CellStyle,
                  reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        selectionStyle = .none

        titleLabel.font = .preferredFont(forTextStyle: .headline)

        detailsLabel.font = .preferredFont(forTextStyle: .subheadline)
        detailsLabel.textColor = .secondaryLabel
        detailsLabel.numberOfLines = 2

        dueDateLabel.font = .preferredFont(forTextStyle: .caption1)
        dueDateLabel.textColor = .secondaryLabel

        priorityStack.axis = .horizontal
        priorityStack.spacing = 4

        flagLabel.text = "❗️"
        flagLabel.isHidden = true

        doneButton.tintColor = .systemGreen
        doneButton.addTarget(self, action: #selector(doneTapped), for: .touchUpInside)

        let vertical = UIStackView(arrangedSubviews: [titleLabel, detailsLabel, dueDateLabel, priorityStack])
        vertical.axis = .vertical
        vertical.spacing = 4

        let trailing = UIStackView(arrangedSubviews: [flagLabel, doneButton])
        trailing.axis = .horizontal
        trailing.spacing = 8
        trailing.alignment = .center

        let horizontal = UIStackView(arrangedSubviews: [vertical, trailing])
        horizontal.axis = .horizontal
        horizontal.spacing = 8
        horizontal.alignment = .center

        horizontal.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(horizontal)

        NSLayoutConstraint.activate([
            horizontal.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            horizontal.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            horizontal.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            horizontal.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])
    }

    @objc private func doneTapped() {
        onToggleDone?()
    }

    func configure(with task: Task) {
        if task.isDone {
            let attributed = NSAttributedString(
                string: task.title,
                attributes: [.strikethroughStyle: NSUnderlineStyle.single.rawValue]
            )
            titleLabel.attributedText = attributed
        } else {
            titleLabel.attributedText = nil
            titleLabel.text = task.title
        }

        if let details = task.details, !details.isEmpty {
            detailsLabel.text = details
            detailsLabel.isHidden = false
        } else {
            detailsLabel.text = nil
            detailsLabel.isHidden = true
        }

        if let date = task.dueDate {
            dueDateLabel.text = Self.dateFormatter.string(from: date)
            dueDateLabel.isHidden = false
        } else {
            dueDateLabel.text = nil
            dueDateLabel.isHidden = true
        }

        priorityStack.arrangedSubviews.forEach { $0.removeFromSuperview() }

        for i in 1...3 {
            let dot = UIView()
            dot.translatesAutoresizingMaskIntoConstraints = false
            dot.layer.cornerRadius = 4
            dot.clipsToBounds = true

            dot.backgroundColor = i <= task.priority
                ? UIColor.systemYellow
                : UIColor.systemGray4

            NSLayoutConstraint.activate([
                dot.widthAnchor.constraint(equalToConstant: 8),
                dot.heightAnchor.constraint(equalToConstant: 8)
            ])

            priorityStack.addArrangedSubview(dot)
        }

        flagLabel.isHidden = !task.isFlagged
        doneButton.setImage(
            UIImage(systemName: task.isDone ? "checkmark.circle.fill" : "checkmark.circle"),
            for: .normal
        )
    }

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter
    }()
}
