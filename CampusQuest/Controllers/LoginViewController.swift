//
//  LoginViewController.swift
//  Uniflow (CampusQuest)
//

import UIKit

class LoginViewController: UIViewController, UITextFieldDelegate {

    @IBOutlet weak var logoImageView: UIImageView!
    @IBOutlet weak var nameTextField: UITextField!
    @IBOutlet weak var emailTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var errorLabel: UILabel!
    @IBOutlet weak var loginButton: UIButton!

    private let viewModel = AuthViewModel()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        applyTheme()
    }

    private func applyTheme() {
        let theme = CampusTheme.current
        view.backgroundColor = theme.canvasBackgroundColor
        loginButton.backgroundColor = theme.primaryColor
        logoImageView.tintColor = theme.primaryColor
    }

    private func setupUI() {
        errorLabel.isHidden = true
        errorLabel.text = ""
        loginButton.layer.cornerRadius = 12
        loginButton.backgroundColor = .systemIndigo

        let symbolConfig = UIImage.SymbolConfiguration(pointSize: 52, weight: .semibold)
        logoImageView.image = UIImage(systemName: "graduationcap.fill", withConfiguration: symbolConfig)
        logoImageView.tintColor = CampusTheme.current.primaryColor
        logoImageView.backgroundColor = .clear
        logoImageView.contentMode = .scaleAspectFit

        nameTextField.delegate = self
        emailTextField.delegate = self
        passwordTextField.delegate = self

        nameTextField.accessibilityLabel = "Full Name"
        emailTextField.accessibilityLabel = "University Email"
        passwordTextField.accessibilityLabel = "Password"
        loginButton.accessibilityLabel = "Sign In or Register"

        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tapGesture)
    }

    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == nameTextField {
            emailTextField.becomeFirstResponder()
        } else if textField == emailTextField {
            passwordTextField.becomeFirstResponder()
        } else {
            textField.resignFirstResponder()
            loginButtonTapped(loginButton)
        }
        return true
    }

    @IBAction func loginButtonTapped(_ sender: UIButton) {
        view.endEditing(true)
        let result = viewModel.validateAndLogin(
            name: nameTextField.text,
            email: emailTextField.text,
            password: passwordTextField.text
        )

        switch result {
        case .success:
            errorLabel.isHidden = true
            navigateToMainApp()
        case .failure(let error):
            errorLabel.text = error.localizedDescription
            errorLabel.isHidden = false
        }
    }

    private func navigateToMainApp() {
        guard let storyboard = storyboard,
              let tabBarVC = storyboard.instantiateViewController(withIdentifier: "MainTabBarController") as? UITabBarController else {
            return
        }

        if let window = view.window {
            window.rootViewController = tabBarVC
            UIView.transition(with: window, duration: 0.3, options: .transitionCrossDissolve, animations: nil)
        } else {
            tabBarVC.modalPresentationStyle = .fullScreen
            present(tabBarVC, animated: true)
        }
    }
}
