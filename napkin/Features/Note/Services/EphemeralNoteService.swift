import Foundation
import Combine
import UserNotifications

final class EphemeralNoteService: ObservableObject {
    @Published var note: Note
    @Published private(set) var deadline: Date = Date().addingTimeInterval(3600)
    @Published private(set) var secondsRemaining: Int = 3600

    private var timerCancellable: AnyCancellable?
    private var autosaveCancellable: AnyCancellable?

    private let preferences: PreferencesStore

    init(preferences: PreferencesStore = .shared) {
        self.preferences = preferences
        
        let shredAt = Date().addingTimeInterval(
            TimeInterval(preferences.defaultDurationSeconds)
        )
        
        let noteText = NotePersistence.load()
        
        self.note = Note(text: noteText, shredAt: shredAt)
        
        resetTimer(to: TimeInterval(preferences.defaultDurationSeconds))
        startTimer()
        scheduleNotification()
        setupAutosave()
    }

    private func setupAutosave() {
        autosaveCancellable = $note
            .map { $0.text }
            .removeDuplicates()
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .sink { text in
                NotePersistence.save(text)
            }
    }

    func resetTimer(to interval: TimeInterval) {
        deadline = Date().addingTimeInterval(interval)
        note.shredAt = deadline
        updateRemaining()
        scheduleNotification()
    }

    func applyDefaultDuration() {
        resetTimer(to: TimeInterval(preferences.defaultDurationSeconds))
    }

    func snooze(by minutes: Int) {
        deadline = deadline.addingTimeInterval(TimeInterval(minutes * 60))
        note.shredAt = deadline
        updateRemaining()
        scheduleNotification()
    }

    func shredNow() {
        note.text = ""
        if preferences.secureDeleteEnabled {
            NotePersistence.secureEraseIfExists()
        } else {
            try? FileManager.default.removeItem(at: NotePersistence.noteURL)
        }
        resetTimer(to: TimeInterval(preferences.defaultDurationSeconds))
    }
    
    private func startTimer() {
        timerCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tick()
            }
    }

    private func tick() {
        updateRemaining()
        if secondsRemaining <= 0 { shredNow() }
    }

    private func updateRemaining() {
        let remaining = Int(ceil(deadline.timeIntervalSinceNow))
        secondsRemaining = max(0, remaining)
    }

    private func scheduleNotification() {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["shredder-warning"]) 
        let secondsUntilWarning = max(0, secondsRemaining - 60)
        guard secondsUntilWarning > 0 else { return }
        let content = UNMutableNotificationContent()
        content.title = "Shredding soon"
        content.body = "Your note will be shredded in 1 minute."
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(secondsUntilWarning), repeats: false)
        let request = UNNotificationRequest(identifier: "shredder-warning", content: content, trigger: trigger)
        center.add(request, withCompletionHandler: nil)
    }
}
