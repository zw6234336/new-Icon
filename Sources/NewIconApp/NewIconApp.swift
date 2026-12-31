import AppKit
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }
}

@main
struct NewIconApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var viewModel = AppViewModel()

    var body: some Scene {
        WindowGroup("NewIcon") {
            MainContentView(viewModel: viewModel)
                .frame(minWidth: 920, minHeight: 600)
                .onAppear {
                    viewModel.bootstrap()
                }
        }
        .defaultSize(width: 1120, height: 740)
        .windowStyle(.titleBar)
    }
}
