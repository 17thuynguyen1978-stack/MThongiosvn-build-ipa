import SwiftUI

@main
struct MthongiosvnIPAApp: App {
    @StateObject private var authViewModel = AuthViewModel()
    @State private var systemCompatibility = SystemCompatibilityChecker.evaluate()

    var body: some Scene {
        WindowGroup {
            RootContainerView(compatibility: systemCompatibility)
                .environmentObject(authViewModel)
                .dynamicTypeSize(.medium)
                .preferredColorScheme(.dark)
        }
    }
}
