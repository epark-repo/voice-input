import AppKit
import SwiftUI
import Combine

@MainActor
final class MenuBarManager: NSObject, NSMenuDelegate {
    private var statusItem: NSStatusItem?
    private var menu: NSMenu?
    private var startStopItem: NSMenuItem?
    private var settingsWindow: NSWindow?
    private var cancellables = Set<AnyCancellable>()
    private let appState = AppState.shared

    func setup() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        updateIcon()
        buildMenu()
        observeState()
    }

    private func observeState() {
        appState.$recordingState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.updateIcon()
                self?.updateMenu()
            }
            .store(in: &cancellables)
    }

    private func updateIcon() {
        guard let button = statusItem?.button else { return }

        let symbolName: String
        let tintColor: NSColor

        switch appState.recordingState {
        case .idle:
            symbolName = "character.bubble.fill"
            tintColor = .secondaryLabelColor
        case .recording:
            symbolName = "character.bubble.fill"
            tintColor = .systemRed
        case .processing:
            symbolName = "ellipsis.bubble.fill"
            tintColor = .systemOrange
        }

        let image = NSImage(systemSymbolName: symbolName, accessibilityDescription: "Voice Input")
        if appState.recordingState == .idle {
            image?.isTemplate = true
            button.image = image
            button.contentTintColor = nil
        } else {
            image?.isTemplate = false
            button.image = image
            button.contentTintColor = tintColor
        }
    }

    private func buildMenu() {
        let menu = NSMenu()
        menu.delegate = self

        let startStopItem = NSMenuItem(title: "Start Recording", action: #selector(toggleRecording), keyEquivalent: "")
        startStopItem.target = self
        self.startStopItem = startStopItem
        menu.addItem(startStopItem)

        menu.addItem(NSMenuItem.separator())

        let settingsItem = NSMenuItem(title: "Settings...", action: #selector(openSettings), keyEquivalent: ",")
        settingsItem.target = self
        menu.addItem(settingsItem)

        menu.addItem(NSMenuItem.separator())

        let quitItem = NSMenuItem(title: "Quit Voice Input", action: #selector(quitApp), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        self.menu = menu
        statusItem?.menu = menu
    }

    // NSMenuDelegate
    nonisolated func menuWillOpen(_ menu: NSMenu) {}

    private func updateMenu() {
        switch appState.recordingState {
        case .idle:
            startStopItem?.title = "Start Recording"
            startStopItem?.isEnabled = true
        case .recording:
            startStopItem?.title = "Stop Recording"
            startStopItem?.isEnabled = true
        case .processing:
            startStopItem?.title = "Processing..."
            startStopItem?.isEnabled = false
        }
    }

    @objc private func toggleRecording() {
        appState.toggleRecording()
    }

    @objc private func openSettings() {
        NSApp.setActivationPolicy(.accessory)

        if let window = settingsWindow {
            window.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        let settingsView = SettingsView()
        let hostingController = NSHostingController(rootView: settingsView)

        let window = NSWindow(contentViewController: hostingController)
        window.title = "Voice Input Settings"
        window.styleMask = [.titled, .closable]
        window.level = .floating
        window.center()
        window.isReleasedWhenClosed = false
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)

        self.settingsWindow = window
    }

    @objc private func quitApp() {
        NSApplication.shared.terminate(nil)
    }
}
