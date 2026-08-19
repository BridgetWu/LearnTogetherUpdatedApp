import SwiftUI
import Combine
import UniformTypeIdentifiers

struct FormSentencesGameView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var dnd = DragContext()

    // Parameter for tense mode
    let tenseMode: TenseMode

    // Game state
    @State private var currentIndex: Int = 0
    @State private var placed: [SentenceItem] = []          // Items in target area (order matters)
    @State private var bank: [SentenceItem] = []            // Items remaining in bank
    @State private var isCorrect: Bool? = nil               // nil = not checked, true/false after check
    @State private var shake: Bool = false

    // Layout
    private let chipHeight: CGFloat = 40

    // Computed property for questions based on tenseMode parameter
    private var questions: [SentenceQuestion] {
        SentenceGameLoader.loadQuestions(from:packForTenseMode(tenseMode))
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Image("sky-background")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                    .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)

                VStack(spacing: 16) {
                    topBar

                    if let imageName = currentQuestion?.imageName {
                        Image(imageName)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 180)
                            .padding(.horizontal, 16)
                            .accessibilityHidden(true)
                    }

                    targetArea
                        .padding(.horizontal, 16)
                        .padding(.top, 8)

                    Spacer(minLength: 12)

                    bankArea
                        .padding(.horizontal, 16)
                        .padding(.bottom, 8)

                    controls
                        .padding(.horizontal, 16)
                        .padding(.bottom, 16)
                }
            }
            .navigationBarHidden(true)
            .onAppear { prepareCurrentQuestion() }
            .environmentObject(dnd)
            .onChange(of: dnd.activeItem) { _ in
                // No-op but needed to refresh views on drag start/end
            }
        }
    }

    private var currentQuestion: SentenceQuestion? {
        guard questions.indices.contains(currentIndex) else { return nil }
        return questions[currentIndex]
    }
    
    // Map TenseMode to corresponding SentencePack
    private func packForTenseMode(_ tenseMode: TenseMode) -> SentencePack {
        switch tenseMode {
        case .presentSimple:
            return .presentSimple
        case .pastSimple:
            return .pastSimple
        case .futureSimple:
            return .futureSimple
        case .presentContinuous:
            return .presentContinuous
        case .pastContinuous:
            return .pastContinuous
        case .futureContinuous:
            return .futureContinuous
        case .presentPerfect:
            return .presentPerfect  // fallback, replace with .presentPerfect if exists
        case .pastPerfect:
            return .pastPerfect  // fallback, replace with .pastPerfect if exists
        }
    }

    /*
    // Fallback image mapping based on some words as a heuristic
    private var currentModeImageName: String? {
        guard let q = currentQuestion else { return nil }
        let s = q.targetSentence.lowercased()
        if s.contains("firefighter") { return "firefighter" }
        if s.contains("shower") { return "girl-showering" }
        if s.contains("photograph") { return "taking-photos" }
        if s.contains("bus") { return "bus-driver" }
        if s.contains("hike") { return "hiking" }
        if s.contains("apple") { return "boy-with-apple" }
        if s.contains("quiz") { return "taking-a-quiz" }
        if s.contains("computer") { return "girl-on-computer" }
        if s.contains("cashier") { return "cashier-and-a-line" }
        return nil
    }
     */

    private var topBar: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(.cyan)
                    .frame(width: 44, height: 44)
                    .background(.white)
                    .clipShape(Circle())
                    .shadow(color: Color.black.opacity(0.2), radius: 4, x: 0, y: 2)
            }
            Spacer()
            Text("Form the sentence")
                .font(.system(size: 20, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 2)
            Spacer()
            Text("\(currentIndex + 1)/\(questions.count)")
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(.cyan.opacity(0.9))
                .clipShape(Capsule())
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    private var targetArea: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Drop here to build the sentence")
                .font(.system(size: 14, weight: .regular))
                .foregroundStyle(.secondary)

            RoundedRectangle(cornerRadius: 12)
                .fill(.white.opacity(0.95))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(borderColorForTarget(), lineWidth: 3)
                )
                .overlay(
                    FlowLayout(items: placed, itemContent: { item in
                        ChipView(text: item.text)
                            .overlay(
                                DraggableOverlay(item: item)
                            )
                            .onTapGesture {
                                // Tap to send back to bank
                                moveFromTargetToBank(item)
                            }
                    })
                    .padding(8)
                    .onDrop(of: [UTType.plainText], delegate: TargetDropDelegate(
                        placed: $placed,
                        bank: $bank,
                        dnd: dnd,
                        currentQuestion: currentQuestion
                    ))
                    .animation(.default, value: placed)
                )
                .modifier(Shake(animatableData: shake ? 1 : 0))
                .frame(minHeight: chipHeight * 2, maxHeight: 180)
        }
    }

    private var bankArea: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Word bank")
                .font(.system(size: 14, weight: .regular))
                .foregroundStyle(.secondary)

            RoundedRectangle(cornerRadius: 12)
                .fill(.white.opacity(0.9))
                .overlay(
                    FlowLayout(items: bank, itemContent: { item in
                        ChipView(text: item.text)
                            .overlay(
                                DraggableOverlay(item: item)
                            )
                            .onTapGesture {
                                moveFromBankToTarget(item)
                            }
                    })
                    .padding(8)
                    .onDrop(of: [UTType.plainText], delegate: BankDropDelegate(
                        placed: $placed,
                        bank: $bank,
                        dnd: dnd
                    ))
                    .animation(.default, value: bank)
                )
                .frame(minHeight: chipHeight * 2, maxHeight: 200)
        }
    }

    private var controls: some View {
        HStack(spacing: 12) {
            Button("Reset") { resetCurrent() }
                .buttonStyle(.borderedProminent)
                .tint(.gray)

            Spacer()

            Button("Check") { validate() }
                .buttonStyle(.borderedProminent)
                .tint(.cyan)
                .disabled(placed.count != currentQuestion?.phrases.count)

            Button("Next") { nextQuestion() }
                .buttonStyle(.borderedProminent)
                .tint(.green)
                .disabled(!(isCorrect ?? false))
        }
    }

    // MARK: - Logic

    private func prepareCurrentQuestion() {
        guard let q = currentQuestion else { return }
        placed = []
        bank = q.phrases.shuffled()
        isCorrect = nil
        shake = false
    }

    private func resetCurrent() {
        prepareCurrentQuestion()
    }

    private func moveFromBankToTarget(_ item: SentenceItem) {
        guard let idx = bank.firstIndex(of: item) else { return }
        withAnimation(.spring) {
            bank.remove(at: idx)
            placed.append(item)
        }
    }

    private func moveFromTargetToBank(_ item: SentenceItem) {
        guard let idx = placed.firstIndex(of: item) else { return }
        withAnimation(.spring) {
            placed.remove(at: idx)
            bank.append(item)
        }
    }

    private func validate() {
        guard let q = currentQuestion else { return }
        let correct = placed.map { $0.text } == q.phrases.map { $0.text }
        isCorrect = correct
        if !correct {
            withAnimation(.default) { shake.toggle() }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                withAnimation(.default) { shake.toggle() }
            }
        }
    }

    private func nextQuestion() {
        guard (isCorrect ?? false) else { return }
        if currentIndex + 1 < questions.count {
            currentIndex += 1
            prepareCurrentQuestion()
        } else {
            // End of pack
            dismiss()
        }
    }

    private func borderColorForTarget() -> Color {
        if let isCorrect = isCorrect {
            return isCorrect ? .green : .red
        }
        return .cyan
    }
}

// MARK: - Drop Delegate for Target Area

private struct TargetDropDelegate: DropDelegate {
    @Binding var placed: [SentenceItem]
    @Binding var bank: [SentenceItem]
    let dnd: DragContext
    let currentQuestion: SentenceQuestion?

    func performDrop(info: DropInfo) -> Bool {
        guard let item = dnd.activeItem else { return false }
        if bank.contains(item) {
            // Move from bank to placed at drop position (end)
            if let idx = bank.firstIndex(of: item) {
                bank.remove(at: idx)
                placed.append(item)
            }
        } else if placed.contains(item) {
            // Reordering within placed is handled by drag and drop reordering gesture
        }
        dnd.activeItem = nil
        return true
    }

    func dropEntered(info: DropInfo) {
        guard let item = dnd.activeItem else { return }
        if placed.contains(item) {
            // Allow reordering inside placed
            // Determine location and reorder accordingly
            if let fromIdx = placed.firstIndex(of: item) {
                let location = info.location
                // Calculate target index based on location relative to chips
                // We approximate by finding nearest chip center horizontally
                if let toIdx = indexForDrop(at: location, in: placed) {
                    if toIdx != fromIdx {
                        withAnimation {
                            placed.move(fromOffsets: IndexSet(integer: fromIdx), toOffset: toIdx > fromIdx ? toIdx + 1 : toIdx)
                        }
                    }
                }
            }
        }
    }

    private func indexForDrop(at location: CGPoint, in items: [SentenceItem]) -> Int? {
        // This function tries to estimate target index for insertion based on the drop location.
        // Since we cannot access exact chip frames here, we approximate by dividing horizontal space evenly.
        // This is a heuristic that works reasonably well given FlowLayout is left-to-right.
        let count = items.count
        guard count > 0 else { return 0 }
        // We assume the chips are about equally spaced horizontally in lines.
        let totalWidth: CGFloat = UIScreen.main.bounds.width - 32 // padding 16 + 16
        let approxWidthPerChip = totalWidth / CGFloat(max(count,1))
        let x = location.x - 16 // adjust for padding
        let idx = max(0, min(count - 1, Int(x / approxWidthPerChip)))
        return idx
    }
}

// MARK: - Drop Delegate for Bank Area (to accept items moved back)

private struct BankDropDelegate: DropDelegate {
    @Binding var placed: [SentenceItem]
    @Binding var bank: [SentenceItem]
    let dnd: DragContext

    func performDrop(info: DropInfo) -> Bool {
        guard let item = dnd.activeItem else { return false }
        if placed.contains(item) {
            if let idx = placed.firstIndex(of: item) {
                placed.remove(at: idx)
                bank.append(item)
            }
        }
        dnd.activeItem = nil
        return true
    }
}

// MARK: - Reusable chip and flow layout

private struct ChipView: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 16, weight: .semibold, design: .rounded))
            .foregroundStyle(.primary)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color.blue.opacity(0.15))
            )
    }
}

// Simple draggable overlay that recognizes drag start from either bank or target.
private struct DraggableOverlay: View {
    let item: SentenceItem
    @EnvironmentObject private var dnd: DragContext

    var body: some View {
        Rectangle()
            .fill(Color.clear)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 2)
                    .onChanged { value in
                        if dnd.activeItem != item {
                            dnd.activeItem = item
                        }
                        dnd.location = value.location
                    }
                    .onEnded { _ in
                        dnd.drop(item: item)
                    }
            )
    }
}

// Very lightweight drag context shared in the view tree to know what is being dragged
final class DragContext: ObservableObject {
    @Published var activeItem: SentenceItem? = nil
    @Published var location: CGPoint = .zero

    var onDrop: ((SentenceItem) -> Void)?

    func drop(item: SentenceItem) {
        onDrop?(item)
        activeItem = nil
    }
}

// Flow layout for chips wrapping to next line
private struct FlowLayout<Item: Identifiable & Hashable, Content: View>: View {
    let items: [Item]
    let itemContent: (Item) -> Content

    init(items: [Item], @ViewBuilder itemContent: @escaping (Item) -> Content) {
        self.items = items
        self.itemContent = itemContent
    }

    var body: some View {
        GeometryReader { geo in
            self.generateContent(in: geo.size)
        }
    }

    private func generateContent(in size: CGSize) -> some View {
        var width: CGFloat = 0
        var height: CGFloat = 0

        return ZStack(alignment: .topLeading) {
            ForEach(items) { item in
                itemContent(item)
                    .padding(4)
                    .alignmentGuide(.leading) { d in
                        if (abs(width - d.width) > size.width) {
                            width = 0
                            height -= d.height
                        }
                        let result = width
                        if item.id == items.last?.id { width = 0 } else { width -= d.width }
                        return result
                    }
                    .alignmentGuide(.top) { _ in
                        let result = height
                        if item.id == items.last?.id { height = 0 }
                        return result
                    }
            }
        }
        .frame(maxWidth: size.width, maxHeight: size.height, alignment: .topLeading)
    }
}

// Shake effect for incorrect answer feedback
private struct Shake: GeometryEffect {
    var amount: CGFloat = 8
    var shakesPerUnit = 3
    var animatableData: CGFloat

    func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(CGAffineTransform(translationX: amount * sin(animatableData * .pi * CGFloat(shakesPerUnit)), y: 0))
    }
}

#Preview (traits: .landscapeLeft) {
    FormSentencesGameView(tenseMode: .presentSimple)
}

