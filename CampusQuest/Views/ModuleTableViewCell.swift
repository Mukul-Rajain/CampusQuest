//
//  ModuleTableViewCell.swift
//  Uniflow (CampusQuest)
//

import UIKit

class ModuleTableViewCell: UITableViewCell {

    @IBOutlet weak var iconImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var summaryLabel: UILabel!
    @IBOutlet weak var statusBadgeLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        iconImageView.layer.cornerRadius = 10
        iconImageView.contentMode = .center
        statusBadgeLabel.layer.cornerRadius = 10
        statusBadgeLabel.layer.masksToBounds = true
    }

    func configure(with module: CampusModule, isCompleted: Bool) {
        let symbolConfig = UIImage.SymbolConfiguration(pointSize: 18, weight: .semibold)
        iconImageView.image = UIImage(systemName: module.iconName, withConfiguration: symbolConfig)

        titleLabel.text = module.title
        summaryLabel.text = module.summary

        if isCompleted {
            iconImageView.tintColor = .systemGreen
            iconImageView.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.14)
            statusBadgeLabel.text = "  Completed  "
            statusBadgeLabel.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.15)
            statusBadgeLabel.textColor = .systemGreen
        } else {
            let theme = CampusTheme.current
            iconImageView.tintColor = theme.primaryColor
            iconImageView.backgroundColor = theme.primaryColor.withAlphaComponent(0.12)
            statusBadgeLabel.text = "  Explore  "
            statusBadgeLabel.backgroundColor = theme.secondaryColor.withAlphaComponent(0.15)
            statusBadgeLabel.textColor = theme.secondaryColor
        }

        accessibilityLabel = "\(module.title), \(isCompleted ? "Completed" : "Not yet completed")"
    }
}
