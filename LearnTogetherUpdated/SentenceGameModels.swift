import SwiftUI

struct SentenceItem: Identifiable, Hashable {
    let id = UUID()
    let text: String
}

struct SentenceQuestion: Identifiable, Hashable {
    let id = UUID()
    let phrases: [SentenceItem]       // Correct order
    let imageName: String?            // Optional prompt image asset name

    var targetSentence: String { phrases.map { $0.text }.joined(separator: " ") }
}

enum SentencePack: String {
    case presentSimple = "PresentSimple"

    var fileName: String { rawValue + ".txt" }
}

enum SentenceGameLoader {
    static func loadQuestions(from pack: SentencePack) -> [SentenceQuestion] {
        guard let url = Bundle.main.url(forResource: pack.rawValue, withExtension: "txt") else {
            print("Sentence file not found: \(pack.fileName)")
            return []
        }
        guard let raw = try? String(contentsOf: url) else { return [] }

        // Each non-empty line is a sentence. Optionally support an image hint after a tab or pipe.
        // Example: "The firefighter pours water on the fire.\tfirefighter"
        let lines = raw.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        return lines.compactMap { line in
            let parts = line.components(separatedBy: "\t").flatMap { $0.components(separatedBy: "|") }
            let sentenceText = parts.first?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            let imageName = parts.count > 1 ? parts[1].trimmingCharacters(in: .whitespacesAndNewlines) : nil
            guard !sentenceText.isEmpty else { return nil }

            // Split into logical phrases by spaces; keep punctuation attached to the last token.
            // You can customize splitting by commas or hyphen later if needed.
            let tokens = sentenceText.split(separator: " ").map { String($0) }
            let items = tokens.map { SentenceItem(text: $0) }
            return SentenceQuestion(phrases: items, imageName: imageName)
        }
    }
}
