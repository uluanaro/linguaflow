//
//  NotificationService.swift
//  LinguaFlow
//
//  Created by uluana_roshina on 07.07.2026.
//
import UserNotifications
import Foundation

final class NotificationService: NotificationServiceProtocol {

    static let shared: NotificationService = .init()
    private init() {}
    
    func requestPermission() async throws {
        let center = UNUserNotificationCenter.current()
        let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
    }

    func scheduleReview(for word: Word) {
        let center = UNUserNotificationCenter.current()
        let content = UNMutableNotificationContent()
        content.title = "Пора повторить слово 🧠"
        content.body = word.original
        content.sound = .default
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: word.nextReviewDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: word.id.uuidString, content: content, trigger: trigger)
        center.add(request)
    }

    func cancelReview(for word: Word) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [word.id.uuidString])
    }
}
