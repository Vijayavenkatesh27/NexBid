//
//  ContentView.swift
//  NexBid
//
//  Created by bitcot on 21/05/26.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var authViewModel = AuthViewModel()

    var body: some View {
        Group {
            if authViewModel.isRestoringSession {
                LaunchLoadingView()
            } else if let user = authViewModel.currentUser {
                destinationView(for: user)
            } else {
                LoginView()
                    .environmentObject(authViewModel)
            }
        }
        .task {
            authViewModel.restoreSession()
        }
    }

    @ViewBuilder
    private func destinationView(for user: AppUser) -> some View {
        switch user.role {
        case .user:
            UserHomeView(user: user, onSignOut: authViewModel.signOut)
        case .supplier:
            SupplierDashboardView(user: user, onSignOut: authViewModel.signOut)
        case .admin:
            AdminPanelView(user: user, onSignOut: authViewModel.signOut)
        }
    }
}

struct LaunchLoadingView: View {
    var body: some View {
        ZStack {
            AuthBackground()

            VStack(spacing: 16) {
                Text("NexBid")
                    .font(.system(size: 34, weight: .black, design: .rounded))
                    .foregroundStyle(.white)

                ProgressView()
                    .tint(.white)
            }
        }
    }
}

#Preview {
    ContentView()
}
