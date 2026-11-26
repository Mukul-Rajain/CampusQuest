//
//  ResultsViewController.swift
//  Uniflow (CampusQuest)
//

import UIKit

class ResultsViewController: UIViewController {

    @IBOutlet weak var statusImageView: UIImageView!
    @IBOutlet weak var resultTitleLabel: UILabel!
    @IBOutlet weak var scoreLabel: UILabel!
    @IBOutlet weak var xpEarnedLabel: UILabel!
    @IBOutlet weak var feedbackLabel: UILabel!
    @IBOutlet weak var unlocksLabel: UILabel!
    @IBOutlet weak var retryButton: UIButton!
    @IBOutlet weak var returnToModulesButton: UIButton!

    var quizResult: QuizResult!
    var viewModel: QuizViewModel!

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Quiz Results"
        navigationItem.hidesBackButton = true
        setupUI()
        processResult()
    }

    private func setupUI() {
        let theme = CampusTheme.current
        view.backgroundColor = theme.canvasBackgroundColor
        retryButton.layer.cornerRadius = 12
        retryButton.setTitleColor(theme.primaryColor, for: .normal)
        returnToModulesButton.layer.cornerRadius = 12
        returnToModulesButton.backgroundColor = theme.primaryColor
        xpEarnedLabel.textColor = theme.primaryColor
    }

    private func processResult() {
        guard let result = quizResult, let viewModel = viewModel else { return }

        scoreLabel.text = "Score: \(result.correctAnswers)/\(result.totalQuestions) (\(result.percentage)%)"
        feedbackLabel.text = viewModel.feedbackMessage(for: result)

        if result.passed {
            let outcome = AppStateManager.shared.recordQuizResult(result)
            statusImageView.image = UIImage(systemName: "checkmark.seal.fill")
            statusImageView.tintColor = .systemGreen
            resultTitleLabel.text = "Module Passed!"
            xpEarnedLabel.text = outcome.newlyUnlockedModule ? "+\(result.earnedPoints) XP Earned" : "Completed (Practice Run)"

            var unlockLines: [String] = []
            if outcome.newlyUnlockedModule {
                unlockLines.append("Map Zone Unlocked: \(result.moduleTitle)")
            }
            for badge in outcome.newlyUnlockedAchievements {
                unlockLines.append("Passport Stamp Earned: \(badge.title)")
            }
            unlocksLabel.text = unlockLines.isEmpty ? "Zone already unlocked on your Campus Map." : unlockLines.joined(separator: "\n")
        } else {
            statusImageView.image = UIImage(systemName: "xmark.octagon.fill")
            statusImageView.tintColor = .systemOrange
            resultTitleLabel.text = "Try Again!"
            xpEarnedLabel.text = "0 XP (60% needed to pass)"
            unlocksLabel.text = "Pass this quiz to unlock the map zone and Passport Stamp."
        }
    }

    @IBAction func retryTapped(_ sender: UIButton) {
        if let viewControllers = navigationController?.viewControllers,
           viewControllers.count >= 2,
           let quizVC = viewControllers[viewControllers.count - 2] as? QuizViewController {
            quizVC.restartQuiz()
        }
        navigationController?.popViewController(animated: true)
    }

    @IBAction func returnToModulesTapped(_ sender: UIButton) {
        navigationController?.popToRootViewController(animated: true)
    }
}
