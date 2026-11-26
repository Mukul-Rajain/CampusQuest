//
//  AchievementTableViewCell.swift
//  Uniflow (CampusQuest)
//

import UIKit

class AchievementTableViewCell: UITableViewCell {

    @IBOutlet weak var badgeImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var requirementLabel: UILabel!
    @IBOutlet weak var statusLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        badgeImageView.layer.cornerRadius = 12
        badgeImageView.contentMode = .center
        statusLabel.layer.cornerRadius = 10
        statusLabel.layer.masksToBounds = true
    }

    func configure(with achievement: Achievement, isUnlocked: Bool) {
        let symbolConfig = UIImage.SymbolConfiguration(pointSize: 18, weight: .semibold)
        badgeImageView.image = UIImage(systemName: achievement.badgeIcon, withConfiguration: symbolConfig)
        titleLabel.text = achievement.title
        requirementLabel.text = achievement.requirement

        if isUnlocked {
            badgeImageView.tintColor = .systemOrange
            badgeImageView.backgroundColor = UIColor.systemYellow.withAlphaComponent(0.20)
            badgeImageView.alpha = 1.0
            titleLabel.textColor = .label
            statusLabel.text = "  Earned  "
            statusLabel.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.15)
            statusLabel.textColor = .systemGreen
        } else {
            badgeImageView.tintColor = .systemGray2
            badgeImageView.backgroundColor = .systemGray6
            badgeImageView.alpha = 0.65
            titleLabel.textColor = .secondaryLabel
            statusLabel.text = "  Locked  "
            statusLabel.backgroundColor = .systemGray5
            statusLabel.textColor = .secondaryLabel
        }

        accessibilityLabel = "\(achievement.title), \(isUnlocked ? "Earned" : "Locked")"
    }
}
