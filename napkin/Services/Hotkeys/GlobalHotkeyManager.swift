import Cocoa

final class GlobalHotkeyManager {
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?

    private var lastRightShiftTapTimestamp: CFTimeInterval = 0
    private let doubleTapThreshold: CFTimeInterval = 0.5
    private var isRightShiftDown: Bool = false

    private let activationHandler: () -> Void

    init(activationHandler: @escaping () -> Void) {
        self.activationHandler = activationHandler
    }

    func start() {
        let eventMask = (1 << CGEventType.flagsChanged.rawValue)
        guard let eventTap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .listenOnly,
            eventsOfInterest: CGEventMask(eventMask),
            callback: { proxy, type, event, refcon in
                let manager = Unmanaged<GlobalHotkeyManager>.fromOpaque(refcon!).takeUnretainedValue()
                return manager.handleEvent(proxy: proxy, type: type, event: event)
            },
            userInfo: UnsafeMutableRawPointer(Unmanaged.passUnretained(self).toOpaque())
        ) else { return }
        self.eventTap = eventTap
        let runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, eventTap, 0)
        self.runLoopSource = runLoopSource
        CFRunLoopAddSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
        CGEvent.tapEnable(tap: eventTap, enable: true)
    }

    func stop() {
        if let eventTap = eventTap { CGEvent.tapEnable(tap: eventTap, enable: false) }
        if let runLoopSource = runLoopSource { CFRunLoopRemoveSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes) }
        eventTap = nil
        runLoopSource = nil
    }

    private func handleEvent(proxy: CGEventTapProxy, type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        switch type {
        case .flagsChanged:
            handleFlagsChanged(event)
        default:
            break
        }
        return Unmanaged.passUnretained(event)
    }

    private func handleFlagsChanged(_ event: CGEvent) {
        let keyCode = event.getIntegerValueField(.keyboardEventKeycode)
        guard keyCode == 60 else { return }
        let shiftDown = event.flags.contains(.maskShift)
        if shiftDown && !isRightShiftDown {
            let now = CFAbsoluteTimeGetCurrent()
            if now - lastRightShiftTapTimestamp <= doubleTapThreshold {
                DispatchQueue.main.async { self.activationHandler() }
                lastRightShiftTapTimestamp = 0
            } else {
                lastRightShiftTapTimestamp = now
            }
        }
        isRightShiftDown = shiftDown
    }
} 
