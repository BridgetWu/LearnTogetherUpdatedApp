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

// Assuming TenseMode is defined somewhere else in your codebase
enum SentencePack: String {
    case presentSimple = "PresentSimple"
    case presentContinuous = "PresentContinuous"
    case presentPerfect = "PresentPerfect"
    case pastSimple = "PastSimple"
    case pastPerfect = "PastPerfect"
    case pastContinuous = "PastContinuous"
    case futureSimple = "FutureSimple"
    case futureContinuous = "FutureContinuous"

    /// Returns the correct filename for the bundle lookup for each tense.
    var fileName: String { rawValue + ".txt" }

    /// Maps a TenseMode to the corresponding SentencePack.
    static func from(tenseMode: TenseMode) -> SentencePack {
        switch tenseMode {
        case .presentSimple: return .presentSimple
        case .presentContinuous: return .presentContinuous
        case .presentPerfect: return .presentPerfect
        case .pastSimple: return .pastSimple
        case .pastPerfect: return .pastPerfect
        case .pastContinuous: return .pastContinuous
        case .futureSimple: return .futureSimple
        case .futureContinuous: return .futureContinuous
        }
    }
}

enum SentenceGameLoader {
    static func loadQuestions(from pack: SentencePack) -> [SentenceQuestion] {
        // Strip .txt if it's already part of fileName
        let resourceName = pack.fileName.replacingOccurrences(of: ".txt", with: "")
        
        guard let url = Bundle.main.url(forResource: resourceName, withExtension: "txt") else {
            print("❌ File not found in Bundle: \(resourceName).txt")
            return []
        }

        guard let raw = try? String(contentsOf: url, encoding: .utf8) else {
            print("❌ Could not read contents of file: \(resourceName).txt")
            return []
        }

        let lines = raw.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        return lines.compactMap { line in
            // Split line by tab OR pipe
            let parts = line.components(separatedBy: CharacterSet(charactersIn: "\t|"))
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            
            guard let sentenceText = parts.first, !sentenceText.isEmpty else { return nil }
            
            // Extract imageName if present
            let imageName = parts.count > 1 && !parts[1].isEmpty ? parts[1] : nil

            let tokens = sentenceText.split(separator: " ").map { String($0) }
            let items = tokens.map { SentenceItem(text: $0) }
            
            return SentenceQuestion(phrases: items, imageName: imageName)
        }
    }
}

/*
 enum SentenceGameLoader {
 static func loadQuestions(from pack: SentencePack) -> [SentenceQuestion] {
 print("Loading \(pack.fileName)" )
 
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
 */
