import SwiftData
import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var appState: AppState
    @Query private var profiles: [UserProfile]

    var body: some View {
        Group {
            if let profile = profiles.first, profile.onboardingCompleted {
                HomeView(profile: profile)
            } else {
                OnboardingContainerView(existingProfile: profiles.first)
            }
        }
        .sheet(isPresented: $appState.showDisclaimer) {
            DisclaimerBanner {
                appState.markDisclaimerSeen()
            }
            .presentationDetents([.medium])
        }
    }
}

