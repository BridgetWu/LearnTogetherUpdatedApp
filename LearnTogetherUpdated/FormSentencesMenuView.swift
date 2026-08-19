import SwiftUI

enum TenseMode: String, CaseIterable, Identifiable, Equatable {
    case presentSimple
    case presentContinuous
    case presentPerfect
    case pastSimple
    case pastPerfect
    case pastContinuous
    case futureSimple
    case futureContinuous

    var id: String { rawValue }

    var displayTitle: String {
        switch self {
        case .presentSimple: return "Present Simple"
        case .presentContinuous: return "Present Continuous"
        case .presentPerfect: return "Present Perfect"
        case .pastSimple: return "Past Simple"
        case .pastPerfect: return "Past Perfect"
        case .pastContinuous: return "Past Continuous"
        case .futureSimple: return "Future Simple"
        case .futureContinuous: return "Future Continuous"
        }
    }
    
    var imageName: String {
        switch self {
        case .presentSimple: return "girl-on-computer"
        case .presentContinuous: return "playing-volleyball"
        case .presentPerfect: return "dog-chasing-ball"
        case .pastSimple: return "washing-clothes"
        case .pastPerfect: return "girl-playing-toy-car"
        case .pastContinuous: return "building-sandcastle"
        case .futureSimple: return "celebrating-birthday"
        case .futureContinuous: return "celebrating-christmas"
        }
    }
}

struct FormSentencesMenuView: View {
    @State private var selectionIndex: Int = 0
    @State private var currentTenseMode: TenseMode? = nil

    var onClose: (() -> Void)?
    var onPlay: ((TenseMode) -> Void)?

    private var currentMode: TenseMode {
        TenseMode.allCases[selectionIndex]
    }

    var body: some View {
        ZStack {
            Image("sky-background")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
                .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)

            VStack(spacing: 32) {
                // Top bar with close button aligned leading
                HStack {
                    Button {
                        onClose?()
                    } label: {
                        Image(systemName: "house.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.cyan)
                            .frame(width: 44, height: 44)
                            .background(.white)
                            .clipShape(Circle())
                            .shadow(color: Color.black.opacity(0.3), radius: 4, x: 0, y: 2)
                    }
                    .accessibilityLabel("Close menu")
                    Spacer()
                }
                .padding(.horizontal, 24)

                HStack(alignment: .center, spacing: 24) {
                    // Left arrow button
                    Button {
                        selectionIndex = (selectionIndex - 1 + TenseMode.allCases.count) % TenseMode.allCases.count
                    } label: {
                        ZStack {
                            Circle()
                                .fill(.white)
                                .frame(width: 56, height: 56)
                                .shadow(color: Color.black.opacity(0.3), radius: 4, x: 0, y: 2)
                            Image(systemName: "chevron.left.circle.fill")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 56, height: 56)
                                .foregroundColor(.cyan)
                                .symbolRenderingMode(.palette)
                        }
                    }
                    .accessibilityLabel("Previous tense")

                    // Card view
                    VStack(spacing: 20) {
                        Image(currentMode.imageName)
                            .resizable()
                            .scaledToFit()
                            .padding(16)

                        Text(currentMode.displayTitle)
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(.primary)
                            .multilineTextAlignment(.center)

                        Button {
                            if let onPlay = onPlay {
                                onPlay(currentMode)
                            } else {
                                currentTenseMode = currentMode
                            }
                        } label: {
                            Text("PLAY")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                                .frame(height: 50)
                                .frame(maxWidth: .infinity)
                                .background(Color.cyan)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .shadow(color: Color.cyan.opacity(0.5), radius: 8, x: 0, y: 4)
                        }
                        .accessibilityLabel("Play \(currentMode.displayTitle)")
                    }
                    .padding(24)
                    .background(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(Color.white)
                            .shadow(color: Color.black.opacity(0.15), radius: 10, x: 0, y: 4)
                    )
                    .frame(minWidth: 280)

                    // Right arrow button
                    Button {
                        selectionIndex = (selectionIndex + 1) % TenseMode.allCases.count
                    } label: {
                        ZStack {
                            Circle()
                                .fill(.white)
                                .frame(width: 56, height: 56)
                                .shadow(color: Color.black.opacity(0.3), radius: 4, x: 0, y: 2)
                            Image(systemName: "chevron.right.circle.fill")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 56, height: 56)
                                .foregroundColor(.cyan)
                                .symbolRenderingMode(.palette)
                        }
                    }
                    .accessibilityLabel("Next tense")
                }
                .padding(.horizontal, 24)

                Spacer(minLength: 24)
            }
            .padding(.top, 20)
        }
        .sheet(item: $currentTenseMode) { mode in
            FormSentencesGameView(tenseMode: mode)
                .environmentObject(DragContext())
                .animation(nil)
        }
    }
}

#Preview (traits: .landscapeLeft) {
    FormSentencesMenuView(
        onClose: { print("Menu closed") },
        onPlay: { mode in print("Play pressed for mode: \(mode.displayTitle)") }
    )
}

