//
//  ProfileViewController.swift
//  Uniflow (CampusQuest)
//

import UIKit

class ProfileViewController: UIViewController, UITextFieldDelegate {

    @IBOutlet weak var avatarImageView: UIImageView!
    @IBOutlet weak var nameTextField: UITextField!
    @IBOutlet weak var emailTextField: UITextField!
    @IBOutlet weak var rankLabel: UILabel!
    @IBOutlet weak var xpLabel: UILabel!
    @IBOutlet weak var modulesCompletedLabel: UILabel!
    @IBOutlet weak var stampsLabel: UILabel!
    @IBOutlet weak var errorLabel: UILabel!
    @IBOutlet weak var themeSegmentedControl: UISegmentedControl!
    @IBOutlet weak var editSaveButton: UIButton!
    @IBOutlet weak var signOutButton: UIButton!

    private let viewModel = ProfileViewModel()
    private var isEditingProfile = false

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Profile"
        setupUI()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        applyTheme()
        refreshProfileData()
    }

    private func setupUI() {
        editSaveButton.layer.cornerRadius = 12
        signOutButton.layer.cornerRadius = 12
        signOutButton.backgroundColor = UIColor.systemRed.withAlphaComponent(0.12)
        signOutButton.setTitleColor(.systemRed, for: .normal)
        errorLabel.isHidden = true

        themeSegmentedControl.selectedSegmentIndex = CampusTheme.current.rawValue
        themeSegmentedControl.accessibilityLabel = "App Color Theme"

        nameTextField.delegate = self
        emailTextField.delegate = self
        setEditingMode(false)

        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tapGesture)
    }

    private func applyTheme() {
        let theme = CampusTheme.current
        view.backgroundColor = theme.canvasBackgroundColor
        avatarImageView.tintColor = theme.primaryColor
        rankLabel.textColor = theme.primaryColor
        xpLabel.textColor = theme.secondaryColor
        editSaveButton.backgroundColor = theme.primaryColor
        themeSegmentedControl.selectedSegmentTintColor = theme.primaryColor
        themeSegmentedControl.setTitleTextAttributes([.foregroundColor: UIColor.white], for: .selected)
    }

    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }

    private func refreshProfileData() {
        if !isEditingProfile {
            nameTextField.text = viewModel.name
            emailTextField.text = viewModel.email
        }
        rankLabel.text = viewModel.rankText
        xpLabel.text = viewModel.xpText
        modulesCompletedLabel.text = viewModel.completedModulesText
        stampsLabel.text = viewModel.stampsEarnedText
    }

    private func setEditingMode(_ editing: Bool) {
        isEditingProfile = editing
        nameTextField.isEnabled = editing
        emailTextField.isEnabled = editing
        nameTextField.borderStyle = editing ? .roundedRect : .none
        emailTextField.borderStyle = editing ? .roundedRect : .none
        editSaveButton.setTitle(editing ? "Save Profile" : "Edit Profile", for: .normal)
    }

    @IBAction func themeChanged(_ sender: UISegmentedControl) {
        CampusTheme.current = CampusTheme(rawValue: sender.selectedSegmentIndex) ?? .plumLime
        CampusTheme.apply(to: view.window)
        applyTheme()
    }

    @IBAction func editSaveTapped(_ sender: UIButton) {
        if isEditingProfile {
            view.endEditing(true)
            if let errorMessage = viewModel.validateAndSave(name: nameTextField.text, email: emailTextField.text) {
                errorLabel.text = errorMessage
                errorLabel.isHidden = false
                return
            }
            errorLabel.isHidden = true
            setEditingMode(false)
            refreshProfileData()
        } else {
            errorLabel.isHidden = true
            setEditingMode(true)
            nameTextField.becomeFirstResponder()
        }
    }

    @IBAction func signOutTapped(_ sender: UIButton) {
        viewModel.signOut()
        guard let storyboard = storyboard,
              let loginVC = storyboard.instantiateViewController(withIdentifier: "LoginViewController") as? LoginViewController,
              let window = view.window else {
            return
        }
        window.rootViewController = loginVC
        CampusTheme.apply(to: window)
        UIView.transition(with: window, duration: 0.3, options: .transitionCrossDissolve, animations: nil)
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}
