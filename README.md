# Pathio Finance Mobile

SwiftUI starter wired for Clerk authentication and a Convex backend.

## Included

- `ClerkKit` + `ClerkKitUI` for auth flows and account management
- `ConvexMobile` + `ClerkConvex` for authenticated realtime data access
- Sample Convex backend in `convex/` with a `profiles` table and `users:*` functions

## Setup

1. Add these Swift packages to the app target in Xcode:
   - `https://github.com/clerk/clerk-ios`
   - `https://github.com/get-convex/convex-swift`
   - `https://github.com/clerk/clerk-convex-swift`
2. Ensure the app target includes products:
   - `ClerkKit`
   - `ClerkKitUI`
   - `ConvexMobile`
   - `ClerkConvex`
3. In Clerk Dashboard:
   - enable Native API
   - add your iOS app under Native applications
   - activate the Convex integration
   - copy the publishable key and Frontend API URL
4. In Xcode Signing & Capabilities, add `Associated Domains` and include your Clerk `webcredentials:` entry.
5. Copy `Config/AppSecrets.xcconfig.example` to `Config/AppSecrets.xcconfig` and set:
   - `CLERK_PUBLISHABLE_KEY`
   - `CLERK_FRONTEND_API_URL`
   - `CONVEX_DEPLOYMENT_URL`
6. Install backend tooling and start Convex:

```bash
npm install
npx convex dev
```

## Backend auth config

The Clerk Convex integration expects `convex/auth.config.ts` to point at your Clerk Frontend API URL and use `applicationID: "convex"`.

## Secrets

Real app secrets should live in `Config/AppSecrets.xcconfig`, which is intended to stay local and out of git.
