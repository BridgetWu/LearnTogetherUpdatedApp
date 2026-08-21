// SecondMenuView.swift
// Secondary menu with two big options

import SwiftUI

struct SecondMenuView: View {
    var onClose: (() -> Void)?
    @State private var showFormSentencesMenu = false
    @State private var selectedTenseMode: TenseMode? = nil

    var body: some View {
        ZStack {
            // Background image: ensure an asset named "sky-background" exists
            Image("sky-background")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
                .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)

            VStack {
                HStack {
                    // Home/back button top-left
                    Button(action: { onClose?() }) {
                        ZStack {
                            Circle()
                                .fill(Color.white.opacity(0.95))
                                .frame(width: 56, height: 56)
                                .shadow(color: Color.black.opacity(0.2), radius: 5, x: 0, y: 2)

                            Image(systemName: "house.fill")
                                .resizable()
                                .scaledToFit()
                                .foregroundStyle(.cyan)
                                .frame(width: 26, height: 26)
                        }
                    }
                    .accessibilityLabel("Home")

                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.top, 24)

                Spacer()

                // Two big circular options
                HStack(spacing: 60) {
                    MenuOption(icon: "pencil.and.outline", title: "Build the sentence") {
                        showFormSentencesMenu = true
                    }
                    MenuOption(icon: "person.2.wave.2.fill", title: "Learn tenses & sentences") {
                        // TODO: Navigate to Learn Tenses game
                    }
                    
                }
                .padding(.bottom, 140)

                Spacer(minLength: 0)
            }
        }
        // Use this to dynamically load all the tenses from txt files
        .sheet(isPresented: $showFormSentencesMenu) {
            FormSentencesMenuView(onClose: { showFormSentencesMenu = false }, onPlay: { mode in
                showFormSentencesMenu = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    // Save the selected mode here instead of toggling a boolean
                    selectedTenseMode = mode
                }
            })
        }
        .fullScreenCover(item: $selectedTenseMode) { mode in
            // Dynamically pass the selected mode to the game view
            FormSentencesGameView(tenseMode: mode)
        }
    }
}

private struct MenuOption: View {
    let icon: String
    let title: String
    let action: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            Button(action: action) {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.95))
                        .frame(width: 140, height: 140)
                        .shadow(color: Color.black.opacity(0.25), radius: 8, x: 0, y: 4)

                    Image(systemName: icon)
                        .resizable()
                        .scaledToFit()
                        .foregroundStyle(.cyan)
                        .frame(width: 56, height: 56)
                }
            }
            .accessibilityLabel(title)

            Text(title)
                .font(.system(size: 22, weight: .semibold, design: .rounded))
                .foregroundStyle(Color.white.opacity(0.95))
                .shadow(color: .black.opacity(0.8), radius: 4, x: 0, y: 2)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 220)
        }
    }
}

#Preview (traits: .landscapeLeft) {
    SecondMenuView(onClose: {})
}
