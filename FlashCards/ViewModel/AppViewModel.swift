import Foundation
import SwiftData
import SwiftUI

enum CardMode: String, CaseIterable {
    case russianToEnglish = "ru_en"
    case englishToRussian = "en_ru"
    case random           = "random"

    var title: String {
        switch self {
        case .russianToEnglish: "Русский → Английский"
        case .englishToRussian: "Английский → Русский"
        case .random:           "Случайно"
        }
    }

    var emoji: String {
        switch self {
        case .russianToEnglish: "🇷🇺 → 🇬🇧"
        case .englishToRussian: "🇬🇧 → 🇷🇺"
        case .random:           "🎲"
        }
    }
}

@Observable
final class AppViewModel {
    var currentWord: Word?
    var isRevealed: Bool = false
    var activeMode: CardMode = .random
    var isDarkTheme: Bool = false

    private var words: [Word] = []
    private var sessionQueue: [Word] = []
    private var resolvedMode: CardMode = .random

    func startSession(mode: CardMode, allWords: [Word]) {
        activeMode = mode
        words = allWords.filter { !$0.isLearned }
        sessionQueue = words.shuffled()
        isRevealed = false
        resolvedMode = resolveMode(mode)
        currentWord = sessionQueue.first
    }

    func nextCard() {
        guard !sessionQueue.isEmpty else { return }
        sessionQueue.removeFirst()
        if sessionQueue.isEmpty {
            sessionQueue = words.shuffled()
        }
        resolvedMode = resolveMode(activeMode)
        isRevealed = false
        currentWord = sessionQueue.first
    }

    func markAsLearned(context: ModelContext) {
        guard let word = currentWord else { return }
        word.isLearned = true
        try? context.save()
        words.removeAll { $0.id == word.id }
        sessionQueue.removeAll { $0.id == word.id }
        if sessionQueue.isEmpty, !words.isEmpty {
            sessionQueue = words.shuffled()
        }
        resolvedMode = resolveMode(activeMode)
        isRevealed = false
        currentWord = sessionQueue.first
    }

    func revealCard() {
        isRevealed = true
    }

    func front(for word: Word) -> String {
        resolvedMode == .russianToEnglish ? word.russian : word.english
    }

    func back(for word: Word) -> String {
        resolvedMode == .russianToEnglish ? word.english : word.russian
    }

    // MARK: - CRUD

    func addWord(english: String, russian: String, context: ModelContext) {
        let word = Word(english: english, russian: russian)
        context.insert(word)
        try? context.save()
    }

    func deleteWords(_ words: [Word], context: ModelContext) {
        for word in words { context.delete(word) }
        try? context.save()
    }

    // MARK: - JSON Import

    @discardableResult
    func importJSON(url: URL, context: ModelContext) -> Int {
        guard url.startAccessingSecurityScopedResource() else { return 0 }
        defer { url.stopAccessingSecurityScopedResource() }
        guard let data = try? Data(contentsOf: url),
              let items = try? JSONDecoder().decode([WordJSON].self, from: data)
        else { return 0 }
        for item in items {
            context.insert(Word(english: item.english, russian: item.russian))
        }
        try? context.save()
        return items.count
    }

    @discardableResult
    func loadBundle(context: ModelContext) -> Int {
        guard let url = Bundle.main.url(forResource: "words", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let items = try? JSONDecoder().decode([WordJSON].self, from: data)
        else { return 0 }
        for item in items {
            context.insert(Word(english: item.english, russian: item.russian))
        }
        try? context.save()
        return items.count
    }

    // MARK: - Private

    private func resolveMode(_ mode: CardMode) -> CardMode {
        if mode == .random {
            return Bool.random() ? .russianToEnglish : .englishToRussian
        }
        return mode
    }
}
