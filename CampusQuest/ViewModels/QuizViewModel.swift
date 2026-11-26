//
//  QuizViewModel.swift
//  Uniflow (CampusQuest)
//

import Foundation

struct AnswerOutcome {
    let isCorrect: Bool
    let explanation: String
    let livesRemaining: Int
    let isGameOver: Bool
}

final class QuizViewModel {

    let module: CampusModule
    let maxLives = 3

    private(set) var currentQuestionIndex = 0
    private(set) var correctAnswers = 0
    private(set) var livesRemaining = 3
    private(set) var isAnswerSubmitted = false

    init(module: CampusModule) {
        self.module = module
    }

    var totalQuestions: Int {
        return module.questions.count
    }

    var currentQuestion: QuizQuestion? {
        guard currentQuestionIndex < module.questions.count else { return nil }
        return module.questions[currentQuestionIndex]
    }

    var questionProgressText: String {
        return "Scenario \(currentQuestionIndex + 1) of \(totalQuestions)"
    }

    func submitAnswer(selectedIndex: Int) -> AnswerOutcome? {
        guard !isAnswerSubmitted, let question = currentQuestion else { return nil }
        isAnswerSubmitted = true

        let isCorrect = (selectedIndex == question.correctOptionIndex)
        if isCorrect {
            correctAnswers += 1
        } else {
            livesRemaining = max(0, livesRemaining - 1)
        }

        return AnswerOutcome(
            isCorrect: isCorrect,
            explanation: question.explanation,
            livesRemaining: livesRemaining,
            isGameOver: livesRemaining == 0
        )
    }

    func advanceToNextQuestion() -> Bool {
        let nextIndex = currentQuestionIndex + 1
        guard nextIndex < module.questions.count else {
            return false
        }
        currentQuestionIndex = nextIndex
        isAnswerSubmitted = false
        return true
    }

    func resetQuiz() {
        currentQuestionIndex = 0
        correctAnswers = 0
        livesRemaining = maxLives
        isAnswerSubmitted = false
    }

    func buildResult() -> QuizResult {
        let earnedPoints = correctAnswers * 30
        return QuizResult(
            moduleID: module.id,
            moduleTitle: module.title,
            correctAnswers: correctAnswers,
            totalQuestions: totalQuestions,
            earnedPoints: earnedPoints,
            livesRemaining: livesRemaining
        )
    }

    func feedbackMessage(for result: QuizResult) -> String {
        if result.passed {
            if result.percentage == 100 {
                return "Outstanding! You navigated every campus scenario like a pro."
            }
            return "Great job! You survived the scenario and unlocked this campus zone."
        } else {
            return "Not quite there yet. Review the survival guide and give it another shot!"
        }
    }
}
