import Foundation

enum AppConfiguration {
    private enum Keys {
        static let clerkPublishableKey = "CLERK_PUBLISHABLE_KEY"
        static let clerkFrontendAPIURL = "CLERK_FRONTEND_API_URL"
        static let convexDeploymentURL = "CONVEX_DEPLOYMENT_URL"
    }

    static let clerkPublishableKey = value(for: Keys.clerkPublishableKey)
    static let clerkFrontendAPIURL = value(for: Keys.clerkFrontendAPIURL)
    static let convexDeploymentURL = value(for: Keys.convexDeploymentURL)

    static var isConfigured: Bool {
        !clerkPublishableKey.isEmpty
            && clerkPublishableKey.hasPrefix("pk_")
            && !clerkFrontendAPIURL.isEmpty
            && !clerkFrontendAPIURL.contains("your-instance")
            && !convexDeploymentURL.isEmpty
            && !convexDeploymentURL.contains("your-deployment")
    }

    private static func value(for key: String) -> String {
        guard let value = Bundle.main.object(forInfoDictionaryKey: key) as? String else {
            return ""
        }

        return value.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
