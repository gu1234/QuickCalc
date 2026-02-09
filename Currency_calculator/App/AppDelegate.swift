import AppKit
import SwiftUI
import KeyboardShortcuts

extension KeyboardShortcuts.Name {
    static let showCalculator = Self("showCalculator", default: .init(.space, modifiers: .option))
}

@MainActor
class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var panelController: FloatingPanelController!
    private let viewModel = CalculatorViewModel()

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupMenuBar()
        setupPanel()
        setupHotKey()

        // Hide dock icon — menu bar app only
        NSApp.setActivationPolicy(.accessory)
    }

    private func setupMenuBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "function", accessibilityDescription: "QuickCalc")
        }

        let menu = NSMenu()
        menu.addItem(withTitle: "Show Calculator", action: #selector(togglePanel), keyEquivalent: "")
        menu.addItem(.separator())
        menu.addItem(withTitle: "Quit", action: #selector(quitApp), keyEquivalent: "q")
        statusItem.menu = menu
    }

    private func setupPanel() {
        panelController = FloatingPanelController(viewModel: viewModel)
    }

    private func setupHotKey() {
        KeyboardShortcuts.onKeyUp(for: .showCalculator) { [weak self] in
            self?.togglePanel()
        }
    }

    @objc private func togglePanel() {
        if panelController.isVisible {
            panelController.hide()
        } else {
            viewModel.reset()
            panelController.show()
        }
    }

    @objc private func quitApp() {
        NSApp.terminate(nil)
    }
}
