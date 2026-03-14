//
//  pathio_finance_mobileApp.swift
//  pathio-finance-mobile
//
//  Created by Andrew Marushko on 3/14/26.
//

import ClerkKit
import SwiftUI

@main
struct pathio_finance_mobileApp: App {
    @State private var appServices = AppServices()
    @State private var appSettings = AppSettings()

    var body: some Scene {
        WindowGroup {
            if let clerk = appServices.clerk {
                ContentView(appServices: appServices)
                    .environment(clerk)
                    .environment(appSettings)
                    .environment(\.locale, Locale(identifier: appSettings.selectedLanguage.localeIdentifier))
                    .preferredColorScheme(appSettings.selectedTheme.colorScheme)
            } else {
                ContentView(appServices: appServices)
                    .environment(appSettings)
                    .environment(\.locale, Locale(identifier: appSettings.selectedLanguage.localeIdentifier))
                    .preferredColorScheme(appSettings.selectedTheme.colorScheme)
            }
        }
    }
}
