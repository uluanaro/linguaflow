//
//  NotificationServiceProtocol.swift
//  LinguaFlow
//
//  Created by uluana_roshina on 07.07.2026.
//
import Foundation

protocol NotificationServiceProtocol {
    func requestPermission() async throws 

    func scheduleReview(for word: Word)

    func cancelReview(for word: Word)
}
