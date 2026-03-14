//
//  ContentView.swift
//  pathio-finance-mobile
//
//  Created by Andrew Marushko on 3/14/26.
//

import ClerkKit
import ClerkKitUI
import Combine
import ConvexMobile
import SwiftUI

struct ContentView: View {
    let appServices: AppServices

    var body: some View {
        Group {
            if appServices.isConfigured, let client = appServices.client {
                StarterRootView(client: client)
            } else {
                StarterSetupView()
            }
        }
    }
}

private enum AppTab: Hashable {
    case home
    case settings
}

private struct StarterRootView: View {
    @Environment(Clerk.self) private var clerk
    let client: ConvexClientWithAuth<String>

    @State private var authState: AuthState<String> = .loading
    @State private var authIsPresented = false
    @State private var settingsIsPresented = false

    var body: some View {
        Group {
            switch authState {
            case .loading:
                ProgressView("auth.checking_session")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            case .unauthenticated:
                SignedOutView(
                    authIsPresented: $authIsPresented,
                    settingsIsPresented: $settingsIsPresented
                )
            case .authenticated:
                AuthenticatedShellView(client: client)
            }
        }
        .task {
            for await latestState in client.authState.values {
                authState = latestState
            }
        }
        .sheet(isPresented: $authIsPresented) {
            AuthView()
        }
        .sheet(isPresented: $settingsIsPresented) {
            SettingsView()
        }
        .prefetchClerkImages()
        .animation(.snappy, value: clerk.session?.id)
    }
}

#Preview {
    ContentView(appServices: AppServices(previewMode: true))
        .environment(AppSettings())
}

private struct SignedOutView: View {
    @Environment(Clerk.self) private var clerk
    @Binding var authIsPresented: Bool
    @Binding var settingsIsPresented: Bool

    @State private var authError: String?
    @State private var isAuthenticatingWithGoogle = false
    @State private var isAuthenticatingWithApple = false

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("starter.title")
                        .font(.largeTitle.bold())
                    Text("starter.subtitle")
                        .font(.body)
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 12) {
                    Label("starter.feature.auth", systemImage: "person.badge.key.fill")
                    Label("starter.feature.convex", systemImage: "bolt.horizontal.circle.fill")
                    Label("starter.feature.shell", systemImage: "lock.shield.fill")
                }
                .font(.callout)

                VStack(spacing: 12) {
                    Button {
                        Task { await signInWithGoogle() }
                    } label: {
                        socialButtonLabel(
                            title: String(localized: "starter.google"),
                            systemImage: "globe",
                            isLoading: isAuthenticatingWithGoogle
                        )
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(isAuthenticatingWithGoogle || isAuthenticatingWithApple)

                    Button {
                        Task { await signInWithApple() }
                    } label: {
                        socialButtonLabel(
                            title: String(localized: "starter.apple"),
                            systemImage: "apple.logo",
                            isLoading: isAuthenticatingWithApple
                        )
                    }
                    .buttonStyle(.bordered)
                    .disabled(isAuthenticatingWithGoogle || isAuthenticatingWithApple)

                    Button(String(localized: "starter.other_options")) {
                        authIsPresented = true
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.secondary)
                }

                if let authError {
                    Text(authError)
                        .font(.footnote)
                        .foregroundStyle(.red)
                }

                Spacer()
            }
            .padding(24)
            .navigationTitle("starter.title")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    SettingsButton {
                        settingsIsPresented = true
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func socialButtonLabel(title: String, systemImage: String, isLoading: Bool) -> some View {
        HStack {
            Image(systemName: systemImage)
            Text(title)
            Spacer()
            if isLoading {
                ProgressView()
                    .controlSize(.small)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func signInWithGoogle() async {
        authError = nil
        isAuthenticatingWithGoogle = true
        defer { isAuthenticatingWithGoogle = false }

        do {
            _ = try await clerk.auth.signInWithOAuth(provider: .google)
        } catch {
            authError = error.localizedDescription
        }
    }

    private func signInWithApple() async {
        authError = nil
        isAuthenticatingWithApple = true
        defer { isAuthenticatingWithApple = false }

        do {
            _ = try await clerk.auth.signInWithApple()
        } catch {
            authError = error.localizedDescription
        }
    }
}

private struct AuthenticatedShellView: View {
    let client: ConvexClientWithAuth<String>

    @State private var selectedTab: AppTab = .home

    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView(client: client)
                .tabItem {
                    Label("tabs.home", systemImage: "house")
                }
                .tag(AppTab.home)

            SettingsView()
                .tabItem {
                    Label("tabs.settings", systemImage: "gearshape")
                }
                .tag(AppTab.settings)
        }
    }
}

private struct DashboardView: View {
    @Environment(Clerk.self) private var clerk
    let client: ConvexClientWithAuth<String>

    @State private var profile = ViewerProfile.empty
    @State private var syncState = String(localized: "dashboard.syncing")
    @State private var syncError: String?

    var body: some View {
        NavigationStack {
            List {
                Section("dashboard.session") {
                    LabeledContent(String(localized: "dashboard.signed_in_as"), value: profile.displayName)
                    LabeledContent(String(localized: "dashboard.email"), value: profile.email)
                    LabeledContent(String(localized: "dashboard.clerk_user_id"), value: profile.clerkUserId)
                    LabeledContent(String(localized: "dashboard.convex_profile"), value: profile.hasProfile ? String(localized: "dashboard.ready") : String(localized: "dashboard.missing"))
                    Text(syncState)
                        .font(.footnote)
                        .foregroundStyle(.secondary)

                    if let syncError {
                        Text(syncError)
                            .font(.footnote)
                            .foregroundStyle(.red)
                    }
                }

                if let imageURL = profile.imageURL, let url = URL(string: imageURL) {
                    Section("dashboard.avatar") {
                        HStack {
                            Spacer()
                            AsyncImage(url: url) { image in
                                image
                                    .resizable()
                                    .scaledToFill()
                            } placeholder: {
                                ProgressView()
                            }
                            .frame(width: 88, height: 88)
                            .clipShape(Circle())
                            Spacer()
                        }
                    }
                }

                Section("dashboard.next_steps") {
                    Label("dashboard.next_steps.models", systemImage: "server.rack")
                    Label("dashboard.next_steps.secrets", systemImage: "key.viewfinder")
                    Label("dashboard.next_steps.domains", systemImage: "link.badge.plus")
                }
                .font(.callout)
            }
            .navigationTitle("dashboard.title")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    UserButton()
                }
            }
        }
        .task {
            await syncProfile()
        }
        .task {
            let updates = client
                .subscribe(to: "users:getViewerProfile", yielding: ViewerProfile.self)
                .replaceError(with: .empty)
                .values

            for await latestProfile in updates {
                profile = latestProfile
            }
        }
    }

    private func syncProfile() async {
        do {
            let status: String = try await client.mutation("users:syncCurrentUser")
            syncState = status
            syncError = nil
        } catch {
            syncState = String(localized: "dashboard.sync_failed")
            syncError = error.localizedDescription
        }
    }
}

private struct StarterSetupView: View {
    @State private var settingsIsPresented = false

    var body: some View {
        NavigationStack {
            List {
                Section("setup.required") {
                    Text("setup.required.body")
                    Text("setup.required.note")
                        .foregroundStyle(.secondary)
                }

                Section("setup.checklist") {
                    Label("setup.checklist.native_api", systemImage: "checklist")
                    Label("setup.checklist.associated_domains", systemImage: "network")
                    Label("setup.checklist.providers", systemImage: "person.crop.circle.badge.checkmark")
                    Label("setup.checklist.apple_capability", systemImage: "apple.logo")
                    Label("setup.checklist.convex", systemImage: "terminal")
                }
            }
            .navigationTitle("setup.title")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    SettingsButton {
                        settingsIsPresented = true
                    }
                }
            }
        }
        .sheet(isPresented: $settingsIsPresented) {
            PreferencesView()
        }
    }
}

private struct SettingsView: View {
    @Environment(AppSettings.self) private var appSettings
    @Environment(Clerk.self) private var clerk
    @Environment(\.dismiss) private var dismiss

    @State private var isSigningOut = false
    @State private var signOutError: String?

    var body: some View {
        NavigationStack {
            List {
                if let user = clerk.user {
                    Section("settings.account") {
                        LabeledContent(String(localized: "settings.user"), value: user.username ?? user.firstName ?? user.id)
                        LabeledContent(String(localized: "settings.email"), value: user.primaryEmailAddress?.emailAddress ?? "Unknown")

                        Button(role: .destructive) {
                            Task { await signOut() }
                        } label: {
                            if isSigningOut {
                                ProgressView()
                            } else {
                                Text("settings.sign_out")
                            }
                        }

                        if let signOutError {
                            Text(signOutError)
                                .font(.footnote)
                                .foregroundStyle(.red)
                        }
                    }
                }

                PreferencesSections(appSettings: appSettings)
            }
            .navigationTitle("settings.title")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("common.done") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func signOut() async {
        signOutError = nil
        isSigningOut = true
        defer { isSigningOut = false }

        do {
            try await clerk.auth.signOut()
            dismiss()
        } catch {
            signOutError = error.localizedDescription
        }
    }
}

private struct PreferencesView: View {
    @Environment(AppSettings.self) private var appSettings
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                PreferencesSections(appSettings: appSettings)
            }
            .navigationTitle("settings.title")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("common.done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

private struct PreferencesSections: View {
    @Bindable var appSettings: AppSettings

    var body: some View {
        Section("settings.language") {
            Picker("language.title", selection: $appSettings.selectedLanguage) {
                ForEach(AppLanguage.allCases) { language in
                    Text(language.displayName)
                        .tag(language)
                }
            }
            .pickerStyle(.inline)
        }

        Section("settings.theme") {
            Picker("theme.title", selection: $appSettings.selectedTheme) {
                ForEach(AppTheme.allCases) { theme in
                    Text(theme.displayName)
                        .tag(theme)
                }
            }
            .pickerStyle(.inline)
        }
    }
}

private struct SettingsButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "gearshape")
        }
    }
}
