import UIKit

final class ProductCell: UICollectionViewCell {

    static let reuseIdentifier = "ProductCell"

    enum Style {
        case orange
        case green
    }

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .semibold)
        label.textColor = .label
        label.numberOfLines = 2
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let priceLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 13, weight: .regular)
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        contentView.layer.cornerRadius = 12
        contentView.layer.borderWidth = 1.5
        contentView.clipsToBounds = true

        contentView.addSubview(titleLabel)
        contentView.addSubview(priceLabel)

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),

            priceLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),
            priceLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),
            priceLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])
    }

    func configure(with product: Product, style: Style) {
        titleLabel.text = product.title
        priceLabel.text = String(format: "$%.2f", product.price)

        switch style {
        case .orange:
            contentView.backgroundColor = UIColor.systemOrange.withAlphaComponent(0.12)
            contentView.layer.borderColor = UIColor.systemOrange.cgColor
        case .green:
            contentView.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.12)
            contentView.layer.borderColor = UIColor.systemGreen.cgColor
        }
    }
}
