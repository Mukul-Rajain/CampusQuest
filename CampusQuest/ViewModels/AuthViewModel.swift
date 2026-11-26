//
//  AuthViewModel.swift
//  Uniflow (CampusQuest)
//

import Foundation

enum AuthValidationError: LocalizedError {
    case emptyName
    case invalidEmail
    case weakPassword

    var errorDescription: String? {
        switch self {
        case .emptyName:
            return "Please enter your full name (at least 2 characters)."
        case .invalidEmail:
            return "Please enter a valid university email address."
        case .weakPassword:
            return "Password must be at least 6 characters long."
        }
    }
}

final class AuthViewModel {

    func validateAndLogin(name: String?, email: String?, password: String?) -> Result<Void, AuthValidationError> {
        let trimmedName = (name ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedEmail = (email ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPassword = (password ?? "").trimmingCharacters(in: .whitespacesAndNewlines)

        guard trimmedName.count >= 2 else {
            return .failure(.emptyName)
        }

        guard isValidEmail(trimmedEmail) else {
            return .failure(.invalidEmail)
        }

        guard trimmedPassword.count >= 6 else {
            return .failure(.weakPassword)
        }

        AppStateManager.shared.login(name: trimmedName, email: trimmedEmail)
        return .success(())
    }

    private func isValidEmail(_ email: String) -> Bool {
        let parts = email.split(separator: "@")
        guard parts.count == 2, !parts[0].isEmpty else { return false }
        let domainParts = parts[1].split(separator: ".")
        return domainParts.count >= 2 && domainParts.allSatisfy { !$0.isEmpty }
    }
}
