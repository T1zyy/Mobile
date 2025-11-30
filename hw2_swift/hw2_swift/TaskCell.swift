import UIKit

final class TaskCell: UITableViewCell {

    private let titleLabel = UILabel()
    private let detailsLabel = UILabel()
    private let priorityStack = UIStackView()
    private let flagLabel = UILabel()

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

        priorityStack.axis = .horizontal
        priorityStack.spacing = 4

        flagLabel.text = "❗️"
        flagLabel.isHidden = true

        let vertical = UIStackView(arrangedSubviews: [titleLabel, detailsLabel, priorityStack])
        vertical.axis = .vertical
        vertical.spacing = 4

        let horizontal = UIStackView(arrangedSubviews: [vertical, flagLabel])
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

    func configure(with task: Task) {
        titleLabel.text = task.title
        detailsLabel.text = task.details

        // цветные точки для приоритета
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
    }
}
