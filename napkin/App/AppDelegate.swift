import Cocoa
import SwiftUI
import UserNotifications

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let hotKeyManager = HotKeyManager()
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        requestNotificationAuthorization()
        hotKeyManager.start()
    }
    
    func applicationWillTerminate(_ notification: Notification) {
        hotKeyManager.stop()
    }

    private func requestNotificationAuthorization() {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }
} 
