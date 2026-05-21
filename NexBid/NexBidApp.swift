//
//  NexBidApp.swift
//  NexBid
//
//  Created by bitcot on 21/05/26.
//

import FirebaseCore
import SwiftUI
import UIKit

@main
struct NexBidApp: App {
    init() {
        FirebaseApp.configure()
        configureAppAppearance()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }

    private func configureAppAppearance() {
        let tabAppearance = UITabBarAppearance()
        tabAppearance.configureWithOpaqueBackground()
        tabAppearance.backgroundColor = UIColor(red: 0.98, green: 0.99, blue: 1.00, alpha: 0.94)
        tabAppearance.shadowColor = UIColor.black.withAlphaComponent(0.08)

        UITabBar.appearance().standardAppearance = tabAppearance
        UITabBar.appearance().scrollEdgeAppearance = tabAppearance
        UITabBar.appearance().tintColor = UIColor(red: 0.96, green: 0.36, blue: 0.13, alpha: 1)
        UITabBar.appearance().unselectedItemTintColor = UIColor(red: 0.18, green: 0.23, blue: 0.31, alpha: 1)

        let navAppearance = UINavigationBarAppearance()
        navAppearance.configureWithOpaqueBackground()
        navAppearance.backgroundColor = UIColor(red: 0.98, green: 0.99, blue: 1.00, alpha: 0.96)
        navAppearance.shadowColor = UIColor.black.withAlphaComponent(0.06)
        navAppearance.titleTextAttributes = [
            .foregroundColor: UIColor(red: 0.06, green: 0.10, blue: 0.18, alpha: 1),
            .font: UIFont.systemFont(ofSize: 17, weight: .bold)
        ]
        navAppearance.largeTitleTextAttributes = [
            .foregroundColor: UIColor(red: 0.06, green: 0.10, blue: 0.18, alpha: 1),
            .font: UIFont.systemFont(ofSize: 34, weight: .bold)
        ]

        UINavigationBar.appearance().standardAppearance = navAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navAppearance
        UINavigationBar.appearance().compactAppearance = navAppearance
        UINavigationBar.appearance().tintColor = UIColor(red: 0.04, green: 0.22, blue: 0.55, alpha: 1)
        UINavigationBar.appearance().barStyle = .default
    }
}
