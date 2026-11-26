//
//  QuizViewController.swift
//  Uniflow (CampusQuest)
//

import UIKit

class QuizViewController: UIViewController {

    @IBOutlet weak var progressLabel: UILabel!
    @IBOutlet weak var life1ImageView: UIImageView!
    @IBOutlet weak var life2ImageView: UIImageView!
    @IBOutlet weak var life3ImageView: UIImageView!
    @IBOutlet weak var scenarioLabel: UILabel!
    @IBOutlet weak var optionButton1: UIButton!
    @IBOutlet weak var optionButton2: UIButton!
    @IBOutlet weak var optionButton3: UIButton!
    @IBOutlet weak var feedbackLabel: UILabel!
    @IBOutlet weak var nextButton: UIButton!

    var viewModel: QuizViewModel!

    private var optionButtons: [UIButton] {
        return [optionButton1, optionButton2, optionButton3]
    }

    private var lifeImageViews: [UIImageView] {
        return [life1ImageView, life2ImageView, life3ImageView]
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = viewModel?.module.title ?? "Survival Quiz"
        configureButtons()
        renderCurrentQuestion()
    }

    private func configureButtons() {
        let theme = CampusTheme.current
        view.backgroundColor = theme.canvasBackgroundColor
        for (index, button) in optionButtons.enumerated() {
            button.tag = index
            button.layer.cornerRadius = 14
            button.layer.borderWidth = 1
            button.layer.borderColor = theme.primaryColor.withAlphaComponent(0.20).cgColor
            button.layer.shadowColor = UIColor.black.cgColor
            button.layer.shadowOpacity = 0.04
            button.layer.shadowRadius = 4
            button.layer.shadowOffset = CGSize(width: 0, height: 2)
            button.titleLabel?.numberOfLines = 0
            button.titleLabel?.textAlignment = .center
        }
        nextButton.layer.cornerRadius = 12
        nextButton.backgroundColor = theme.primaryColor
    }

    func restartQuiz() {
        viewModel.resetQuiz()
        renderCurrentQuestion()
    }

    private func renderCurrentQuestion() {
        guard let question = viewModel.currentQuestion else { return }

        progressLabel.text = viewModel.questionProgressText
        scenarioLabel.text = question.scenarioText
        feedbackLabel.text = ""
        feedbackLabel.isHidden = true
        nextButton.isHidden = true

        for (index, button) in optionButtons.enumerated() {
            if index < question.options.count {
                button.isHidden = false
                button.isEnabled = true
                button.setTitle(question.options[index], for: .normal)
                button.backgroundColor = .secondarySystemGroupedBackground
                button.setTitleColor(.label, for: .normal)
            } else {
                button.isHidden = true
            }
        }

        updateLivesDisplay()
    }

    private func updateLivesDisplay() {
        let remaining = viewModel.livesRemaining
        for (index, imageView) in lifeImageViews.enumerated() {
            let isActive = index < remaining
            imageView.image = UIImage(systemName: isActive ? "heart.fill" : "heart")
            imageView.tintColor = isActive ? .systemRed : .systemGray4
        }
    }

    @IBAction func optionButtonTapped(_ sender: UIButton) {
        guard let outcome = viewModel.submitAnswer(selectedIndex: sender.tag) else { return }

        // Disable all option buttons immediately to prevent double scoring
        for button in optionButtons {
            button.isEnabled = false
        }

        if outcome.isCorrect {
            sender.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.2)
            sender.setTitleColor(.systemGreen, for: .normal)
            feedbackLabel.text = "Correct! \(outcome.explanation)"
            feedbackLabel.textColor = .systemGreen
        } else {
            sender.backgroundColor = UIColor.systemRed.withAlphaComponent(0.2)
            sender.setTitleColor(.systemRed, for: .normal)
            feedbackLabel.text = "Wrong! (-1 Shield) \(outcome.explanation)"
            feedbackLabel.textColor = .systemRed
        }

        feedbackLabel.isHidden = false
        updateLivesDisplay()

        if outcome.isGameOver {
            showGameOverAlert()
        } else {
            let isLastQuestion = (viewModel.currentQuestionIndex + 1 >= viewModel.totalQuestions)
            nextButton.setTitle(isLastQuestion ? "See Results" : "Next Scenario", for: .normal)
            nextButton.isHidden = false
        }
    }

    @IBAction func nextButtonTapped(_ sender: UIButton) {
        if viewModel.advanceToNextQuestion() {
            renderCurrentQuestion()
        } else {
            performSegue(withIdentifier: "ShowResults", sender: nil)
        }
    }

    private func showGameOverAlert() {
        let alert = UIAlertController(
            title: "Out of Accuracy Shields!",
            message: "You lost all 3 shields in this survival quiz. Review the guide or retry the quiz.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Retry Quiz", style: .default) { [weak self] _ in
            self?.restartQuiz()
        })
        alert.addAction(UIAlertAction(title: "Back to Guide", style: .cancel) { [weak self] _ in
            self?.navigationController?.popViewController(animated: true)
        })
        present(alert, animated: true)
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "ShowResults",
           let resultsVC = segue.destination as? ResultsViewController {
            resultsVC.quizResult = viewModel.buildResult()
            resultsVC.viewModel = viewModel
        }
    }
}
