//
//  NotificationServiceSpy.swift
//  LinguaFlow
//
//  Created by uluana_roshina on 08.07.2026.
//
import Foundation
@testable import LinguaFlow

final class NotificationServiceSpy: NotificationServiceProtocol {
    var requestPermissionCalled = false
    func requestPermission() async throws {
        requestPermissionCalled = true
    }
    var scheduleReviewCalled = false
    var scheduledWord: Word?
    func scheduleReview(for word: Word) {
        scheduleReviewCalled = true
        scheduledWord = word
    }
    var cancelReviewCalled = false
    var cancelledWord: Word?
    func cancelReview(for word: Word) {
        cancelReviewCalled = true
        cancelledWord = word
    }
}
