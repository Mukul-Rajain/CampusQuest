//
//  CampusModels.swift
//  Uniflow (CampusQuest)
//

import Foundation

struct UserProfile: Codable {
    var name: String
    var email: String
    var totalXP: Int
    var completedModuleIDs: [String]
    var unlockedAchievementIDs: [String]

    var campusRank: String {
        switch totalXP {
        case 0..<100: return "Lost Fresher"
        case 100..<250: return "Block Navigator"
        default: return "Campus Pro"
        }
    }

    var progressToNextRank: Float {
        if totalXP < 100 { return Float(totalXP) / 100.0 }
        if totalXP < 250 { return Float(totalXP - 100) / 150.0 }
        return 1.0
    }
}

struct CampusModule: Codable {
    let id: String
    let title: String
    let summary: String
    let guideText: String
    let iconName: String        // SF Symbol name
    let latitude: Double        // MapKit coordinate (UniFlow-ready)
    let longitude: Double
    let questions: [QuizQuestion]
}

struct QuizQuestion: Codable {
    let id: String
    let scenarioText: String
    let options: [String]
    let correctOptionIndex: Int
    let explanation: String
}

struct QuizResult {
    let moduleID: String
    let moduleTitle: String
    let correctAnswers: Int
    let totalQuestions: Int
    let earnedPoints: Int
    let livesRemaining: Int

    var percentage: Int {
        guard totalQuestions > 0 else { return 0 }
        return Int((Double(correctAnswers) / Double(totalQuestions)) * 100)
    }

    var passed: Bool {
        return percentage >= 60 && livesRemaining > 0
    }
}

struct Achievement: Codable {
    let id: String
    let title: String
    let requirement: String
    let badgeIcon: String       // SF Symbol name
    let requiredModuleID: String? // nil = Master "Campus Explorer" badge
}

struct InsiderTip: Codable {
    let moduleId: String
    let tipTitle: String
    let tipBody: String
}
