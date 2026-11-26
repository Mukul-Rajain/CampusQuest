//
//  AchievementsViewController.swift
//  Uniflow (CampusQuest)
//

import UIKit

class AchievementsViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {

    @IBOutlet weak var summaryLabel: UILabel!
    @IBOutlet weak var tableView: UITableView!

    private var achievements: [Achievement] {
        return AppStateManager.shared.achievements
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Campus Passport"
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 84
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        let bg = CampusTheme.current.canvasBackgroundColor
        view.backgroundColor = bg
        tableView.backgroundColor = bg
        let unlockedCount = AppStateManager.shared.currentUser?.unlockedAchievementIDs.count ?? 0
        summaryLabel.text = "\(unlockedCount) of \(achievements.count) Passport Stamps Collected"
        tableView.reloadData()
    }

    // MARK: - UITableViewDataSource

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return achievements.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "AchievementCell", for: indexPath) as? AchievementTableViewCell else {
            return UITableViewCell()
        }
        let achievement = achievements[indexPath.row]
        let isUnlocked = AppStateManager.shared.isAchievementUnlocked(achievement.id)
        cell.configure(with: achievement, isUnlocked: isUnlocked)
        return cell
    }
}
