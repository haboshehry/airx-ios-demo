import SwiftUI

@main
struct AirXDemoApp: App {
    @StateObject private var store = AppStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .preferredColorScheme(nil)
        }
    }
}

struct RootView: View {
    @EnvironmentObject private var store: AppStore
    @State private var tab: Tab = .home

    enum Tab: String, CaseIterable, Identifiable {
        case home, locations, plans, account
        var id: String { rawValue }

        var title: String {
            switch self {
            case .home: return "Connect"
            case .locations: return "Locations"
            case .plans: return "Plans"
            case .account: return "Account"
            }
        }

        var icon: String {
            switch self {
            case .home: return "shield.lefthalf.filled"
            case .locations: return "globe"
            case .plans: return "creditcard"
            case .account: return "person.crop.circle"
            }
        }
    }

    var body: some View {
        Group {
            if store.session == nil {
                WelcomeView()
            } else {
                TabView(selection: $tab) {
                    HomeView()
                        .tabItem { Label(Tab.home.title, systemImage: Tab.home.icon) }
                        .tag(Tab.home)
                    LocationsView()
                        .tabItem { Label(Tab.locations.title, systemImage: Tab.locations.icon) }
                        .tag(Tab.locations)
                    PlansView()
                        .tabItem { Label(Tab.plans.title, systemImage: Tab.plans.icon) }
                        .tag(Tab.plans)
                    AccountView()
                        .tabItem { Label(Tab.account.title, systemImage: Tab.account.icon) }
                        .tag(Tab.account)
                }
                .tint(Theme.ink)
            }
        }
        .task { await store.bootstrap() }
    }
}
