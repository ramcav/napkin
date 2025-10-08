//
//  HotKeyManager.swift
//  napkin
//
//  Created by Ricardo Mendez Cavalieri on 9/10/25.
//

import Foundation
import Cocoa

/// Manages global and local hotkey monitoring for the application
final class HotKeyManager {
    
    private var lastShiftPressTime: Date?
    private let doublePressInterval: TimeInterval = 0.5 // 500ms window for double-press
    private var globalEventMonitor: Any?
    private var localEventMonitor: Any?
    
    init() {}
    
    deinit {
        stop()
    }
    
    func start() {
        setupDoubleShiftMonitor()
    }
    
    func stop() {
        if let monitor = globalEventMonitor {
            NSEvent.removeMonitor(monitor)
            globalEventMonitor = nil
        }
        if let monitor = localEventMonitor {
            NSEvent.removeMonitor(monitor)
            localEventMonitor = nil
        }
        lastShiftPressTime = nil
    }
    
    
    private func setupDoubleShiftMonitor() {
        globalEventMonitor = NSEvent.addGlobalMonitorForEvents(matching: .flagsChanged) { [weak self] event in
            self?.handleFlagsChanged(event)
        }
        
        localEventMonitor = NSEvent.addLocalMonitorForEvents(matching: .flagsChanged) { [weak self] event in
            self?.handleFlagsChanged(event)
            return event
        }
    }

    private func handleFlagsChanged(_ event: NSEvent) {
        let shiftPressed = event.modifierFlags.contains(.shift)
        
        guard shiftPressed && (event.keyCode == 56 || event.keyCode == 60) else {
            return
        }
        
        let now = Date()
        
        if let lastPress = lastShiftPressTime {
            let timeSinceLastPress = now.timeIntervalSince(lastPress)
            
            if timeSinceLastPress <= doublePressInterval {
                bringAppToFront()
                lastShiftPressTime = nil
                return
            }
        }
        
        lastShiftPressTime = now
    }
    
    private func bringAppToFront() {
        DispatchQueue.main.async {
            NSApp.activate(ignoringOtherApps: true)
            if let window = NSApp.windows.first {
                window.makeKeyAndOrderFront(nil)
            }
        }
    }
}
