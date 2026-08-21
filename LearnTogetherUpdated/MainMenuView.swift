// MainMenuView.swift
// Main menu for the kid's learning game

import SwiftUI

struct MainMenuView: View {
    @State private var showSecondMenu = false
    @State private var showSettings = false

    var body: some View {
        ZStack {
            // Background image: ensure an asset named "app-background" exists
            Image("app-background")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
                // Keeps the image's layout footprint strictly inside the screen bounds
                .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)

            VStack {
                Spacer().frame(height: 40)

                // App title styled large and friendly
                Text("LearnTogether")
                    .font(.system(size: 64, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .shadow(color: Color.black.opacity(0.25), radius: 6, x: 0, y: 3)
                    .padding(.top, 45)

                Spacer()

                // Play button in the center
                Button(action: { showSecondMenu = true }) {
                    ZStack {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 140, height: 140)
                            .shadow(color: Color.black.opacity(0.25), radius: 8, x: 0, y: 4)

                        Circle()
                            .stroke(Color.yellow, lineWidth: 10)
                            .frame(width: 140, height: 140)

                        Image(systemName: "play.fill")
                            .resizable()
                            .scaledToFit()
                            .foregroundStyle(Color.yellow)
                            .frame(width: 56, height: 56)
                    }
                }
                .accessibilityLabel("Start")
                .padding(.bottom, 60)

                HStack {
                    // Settings button bottom-left
                    Button(action: { showSettings = true }) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(Color.white.opacity(0.9))
                                .frame(width: 64, height: 64)
                                .shadow(color: Color.black.opacity(0.2), radius: 5, x: 0, y: 2)

                            Image(systemName: "gearshape.fill")
                                .resizable()
                                .scaledToFit()
                                .foregroundStyle(Color.cyan)
                                .frame(width: 30, height: 30)
                        }
                    }
                    .accessibilityLabel("Settings")

                    Spacer()
                }
                .padding(.horizontal, 8)
                .padding(.bottom, 30)
            }
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
        .fullScreenCover(isPresented: $showSecondMenu) {
            SecondMenuView(onClose: { showSecondMenu = false })
        }
    }
}

#Preview (traits: .landscapeLeft) {
    MainMenuView()
}

// Simple placeholder settings view to keep things compiling
struct SettingsView: View {
    var body: some View {
        NavigationStack {
            Form {
                Section("Audio") {
                    Toggle("Music", isOn: .constant(true))
                    Toggle("Sound Effects", isOn: .constant(true))
                }
                Section("Accessibility") {
                    Toggle("High Contrast", isOn: .constant(false))
                    Toggle("Large Text", isOn: .constant(true))
                }
            }
            .navigationTitle("Settings")
        }
    }
}

