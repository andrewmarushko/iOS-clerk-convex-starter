import ClerkConvex
import ClerkKit
import ConvexMobile
import Foundation

@MainActor
@Observable
final class AppServices {
    let clerk: Clerk?
    let client: ConvexClientWithAuth<String>?
    let isConfigured: Bool

    init(previewMode: Bool = false) {
        let shouldConfigure = !previewMode && AppConfiguration.isConfigured
        isConfigured = shouldConfigure

        if shouldConfigure {
            let configuredClerk = Clerk.configure(publishableKey: AppConfiguration.clerkPublishableKey)
            let authProvider = ClerkConvexAuthProvider()
            let convexClient = ConvexClientWithAuth<String>(
                deploymentUrl: AppConfiguration.convexDeploymentURL,
                authProvider: authProvider
            )
            authProvider.bind(client: convexClient)

            clerk = configuredClerk
            client = convexClient
        } else {
            clerk = nil
            client = nil
        }
    }
}

struct ViewerProfile: Codable, Equatable {
    let clerkUserId: String
    let email: String
    let displayName: String
    let imageURL: String?
    let hasProfile: Bool

    static let empty = ViewerProfile(
        clerkUserId: "pending",
        email: "pending",
        displayName: "Loading…",
        imageURL: nil,
        hasProfile: false
    )
}
