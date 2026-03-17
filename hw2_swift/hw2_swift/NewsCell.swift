import UIKit

final class NewsCell: UITableViewCell {

    private let previewImageView = UIImageView()
    private let titleLabel = UILabel()
    private let abstractLabel = UILabel()
    private let metaLabel = UILabel()

    private var currentImageUrl: URL?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        currentImageUrl = nil
        previewImageView.image = nil
    }

    private func setup() {
        selectionStyle = .none

        previewImageView.contentMode = .scaleAspectFill
        previewImageView.clipsToBounds = true
        previewImageView.backgroundColor = UIColor.systemGray5
        previewImageView.layer.cornerRadius = 8

        titleLabel.font = .preferredFont(forTextStyle: .headline)
        titleLabel.numberOfLines = 0

        abstractLabel.font = .preferredFont(forTextStyle: .subheadline)
        abstractLabel.textColor = .secondaryLabel
        abstractLabel.numberOfLines = 0

        metaLabel.font = .preferredFont(forTextStyle: .caption1)
        metaLabel.textColor = .secondaryLabel

        let textStack = UIStackView(arrangedSubviews: [titleLabel, abstractLabel, metaLabel])
        textStack.axis = .vertical
        textStack.spacing = 6

        let root = UIStackView(arrangedSubviews: [previewImageView, textStack])
        root.axis = .horizontal
        root.spacing = 12
        root.alignment = .top
        root.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(root)

        NSLayoutConstraint.activate([
            previewImageView.widthAnchor.constraint(equalToConstant: 90),
            previewImageView.heightAnchor.constraint(equalToConstant: 90),
            root.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            root.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            root.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            root.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])
    }

    func configure(with item: NewsItem, formatter: DateFormatter) {
        titleLabel.text = item.title
        abstractLabel.text = item.abstractText
        let dateText = formatter.string(from: item.publishedAt)
        metaLabel.text = "\(item.source) • \(dateText)"

        previewImageView.image = UIImage(systemName: "photo")
        if let url = item.imageUrl {
            currentImageUrl = url
            ImageCache.shared.image(for: url) { [weak self] image in
                guard let self = self, self.currentImageUrl == url else { return }
                if let image = image {
                    self.previewImageView.image = image
                }
            }
        }
    }
}
