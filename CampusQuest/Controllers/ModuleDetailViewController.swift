//
//  ModuleDetailViewController.swift
//  Uniflow (CampusQuest)
//

import UIKit

class ModuleDetailViewController: UIViewController {

    @IBOutlet weak var iconImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var guideTextView: UITextView!
    @IBOutlet weak var tipCardView: UIView!
    @IBOutlet weak var tipStatusLabel: UILabel!
    @IBOutlet weak var tipBodyLabel: UILabel!
    @IBOutlet weak var tipActivityIndicator: UIActivityIndicatorView!
    @IBOutlet weak var retryTipButton: UIButton!
    @IBOutlet weak var startQuizButton: UIButton!

    var module: CampusModule!

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadInsiderTip()
    }

    private func setupUI() {
        title = "Survival Guide"
        guard let module = module else { return }

        let theme = CampusTheme.current
        view.backgroundColor = theme.canvasBackgroundColor

        let symbolConfig = UIImage.SymbolConfiguration(pointSize: 20, weight: .semibold)
        iconImageView.image = UIImage(systemName: module.iconName, withConfiguration: symbolConfig)
        iconImageView.tintColor = theme.primaryColor
        iconImageView.backgroundColor = theme.primaryColor.withAlphaComponent(0.12)
        iconImageView.layer.cornerRadius = 10
        iconImageView.contentMode = .center

        titleLabel.text = module.title
        guideTextView.text = module.guideText
        guideTextView.layer.cornerRadius = 16
        guideTextView.layer.borderWidth = 1
        guideTextView.layer.borderColor = UIColor.separator.withAlphaComponent(0.4).cgColor
        guideTextView.textContainerInset = UIEdgeInsets(top: 16, left: 14, bottom: 16, right: 14)

        tipCardView.layer.cornerRadius = 16
        tipCardView.layer.borderWidth = 1
        tipCardView.layer.borderColor = theme.primaryColor.withAlphaComponent(0.28).cgColor
        tipCardView.backgroundColor = theme.primaryColor.withAlphaComponent(0.10)

        startQuizButton.layer.cornerRadius = 12
        startQuizButton.backgroundColor = theme.primaryColor
        retryTipButton.tintColor = theme.primaryColor

        startQuizButton.accessibilityLabel = "Start Survival Quiz for \(module.title)"
        retryTipButton.accessibilityLabel = "Retry loading Senior Insider Tip"
    }

    private func loadInsiderTip() {
        guard let module = module else { return }

        tipActivityIndicator.startAnimating()
        tipActivityIndicator.isHidden = false
        retryTipButton.isHidden = true
        tipStatusLabel.text = "Fetching Senior Insider Tip..."
        tipStatusLabel.textColor = .secondaryLabel
        tipBodyLabel.text = ""

        InsiderTipService.shared.fetchTip(for: module.id) { [weak self] result in
            guard let self = self else { return }
            self.tipActivityIndicator.stopAnimating()
            self.tipActivityIndicator.isHidden = true

            switch result {
            case .success(let tip):
                self.tipStatusLabel.text = "Senior Insider Tip: \(tip.tipTitle)"
                self.tipStatusLabel.textColor = .systemIndigo
                self.tipBodyLabel.text = tip.tipBody
                self.retryTipButton.isHidden = true

            case .failure(let error):
                self.tipStatusLabel.text = "Senior Insider Tip Unavailable"
                self.tipStatusLabel.textColor = .systemOrange
                self.tipBodyLabel.text = error.localizedDescription
                self.retryTipButton.isHidden = false
            }
        }
    }

    @IBAction func retryTipTapped(_ sender: UIButton) {
        loadInsiderTip()
    }

    @IBAction func startQuizTapped(_ sender: UIButton) {
        performSegue(withIdentifier: "ShowQuiz", sender: nil)
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "ShowQuiz",
           let quizVC = segue.destination as? QuizViewController,
           let module = module {
            quizVC.viewModel = QuizViewModel(module: module)
        }
    }
}
