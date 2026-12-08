import SwiftUI

/* ------------------------------- welcome -------------------------------- */

struct WelcomeView: View {
    @EnvironmentObject private var store: AppStore
    @State private var notice: String?

    var body: some View {
        VStack(spacing: 18) {
            Spacer()

            ZStack {
                Circle()
                    .fill(Theme.paper.opacity(0.06))
                    .frame(width: 118, height: 118)
                Image(systemName: "shield.lefthalf.filled")
                    .font(.system(size: 52, weight: .semibold))
                    .foregroundStyle(Theme.paper)
            }

            Text("AirX")
                .font(.system(size: 38, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.paper)

            Text("Fast, encrypted internet\non every device")
                .font(.system(size: 16))
                .multilineTextAlignment(.center)
                .foregroundStyle(Theme.muted)

            Spacer()

            VStack(spacing: 10) {
                Button("Continue with Google") {
                    notice = "Google sign-in needs the OAuth client id and the NetworkExtension entitlement (paid account)."
                }
                .buttonStyle(PrimaryButtonStyle())

                Button("Continue with Apple") {
                    notice = "Sign in with Apple requires the capability + a paid developer account."
                }
                .buttonStyle(PrimaryButtonStyle(filled: false))

                Button("Browse the demo") { store.continueAsGuest() }
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Theme.accent)
                    .padding(.top, 6)
            }

            Text("Demo build · no tunnel engine linked")
                .font(.system(size: 12))
                .foregroundStyle(Theme.muted.opacity(0.8))
                .padding(.top, 4)
        }
        .padding(24)
        .screenBackground()
        .alert("Not available in this build", isPresented: Binding(
            get: { notice != nil },
            set: { if !$0 { notice = nil } }
        )) {
            Button("OK", role: .cancel) { notice = nil }
        } message: {
            Text(notice ?? "")
        }
    }
}

/* --------------------------------- home ---------------------------------- */

struct HomeView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    ZStack {
                        Circle()
                            .fill(Theme.paper.opacity(0.05))
                            .frame(width: 210, height: 210)
                        Circle()
                            .stroke(Theme.paper.opacity(0.15), lineWidth: 1)
                            .frame(width: 210, height: 210)
                        VStack(spacing: 6) {
                            Image(systemName: "shield.slash")
                                .font(.system(size: 44, weight: .regular))
                            Text("Disconnected")
                                .font(.system(size: 15, weight: .medium))
                        }
                        .foregroundStyle(Theme.muted)
                    }
                    .padding(.top, 8)

                    Button {
                        // Engine not linked in the demo build.
                    } label: {
                        Text("Connect")
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(true)
                    .opacity(0.5)

                    Text("The tunnel engine ships with the production build.")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.muted)

                    Card {
                        HStack {
                            if let flag = store.selected?.flagURL {
                                AsyncImage(url: flag) { image in
                                    image.resizable().scaledToFill()
                                } placeholder: {
                                    Color.white.opacity(0.1)
                                }
                                .frame(width: 26, height: 18)
                                .clipShape(RoundedRectangle(cornerRadius: 4))
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text(store.selected?.name ?? "No location")
                                    .font(.system(size: 15, weight: .semibold))
                                Text(store.selected?.protocols.joined(separator: " · ") ?? "—")
                                    .font(.system(size: 12))
                                    .foregroundStyle(Theme.muted)
                            }
                            Spacer()
                            Text("\(store.selected?.servers ?? 0)")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(Theme.muted)
                        }
                        .foregroundStyle(Theme.paper)
                    }

                    HStack(spacing: 12) {
                        metric("Countries", "\(store.countries.count)")
                        metric("Servers", "\(store.countries.reduce(0) { $0 + $1.servers })")
                        metric("Protocols", "6")
                    }
                }
                .padding(20)
            }
            .screenBackground()
            .navigationTitle("AirX")
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .task { await store.refresh() }
    }

    private func metric(_ title: String, _ value: String) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 4) {
                Text(value).font(.system(size: 22, weight: .bold)).foregroundStyle(Theme.paper)
                Text(title).font(.system(size: 11)).foregroundStyle(Theme.muted)
            }
        }
    }
}

/* ------------------------------- locations ------------------------------- */

struct LocationsView: View {
    @EnvironmentObject private var store: AppStore
    @State private var query = ""

    private var filtered: [Country] {
        guard !query.isEmpty else { return store.countries }
        return store.countries.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        NavigationStack {
            List(filtered) { country in
                Button {
                    store.selected = country
                } label: {
                    HStack(spacing: 12) {
                        AsyncImage(url: country.flagURL) { image in
                            image.resizable().scaledToFill()
                        } placeholder: {
                            RoundedRectangle(cornerRadius: 4).fill(Color.white.opacity(0.12))
                        }
                        .frame(width: 30, height: 21)
                        .clipShape(RoundedRectangle(cornerRadius: 4))

                        VStack(alignment: .leading, spacing: 2) {
                            Text(country.name).font(.system(size: 15, weight: .medium))
                            Text(country.protocols.joined(separator: " · "))
                                .font(.system(size: 11))
                                .foregroundStyle(Theme.muted)
                        }
                        Spacer()
                        Text("\(country.servers)")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Theme.muted)
                        if store.selected?.code == country.code {
                            Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.accent)
                        }
                    }
                }
                .listRowBackground(Theme.surface)
            }
            .scrollContentBackground(.hidden)
            .background(Theme.ink)
            .searchable(text: $query, prompt: "Search country")
            .navigationTitle("Locations")
            .toolbarColorScheme(.dark, for: .navigationBar)
            .tint(Theme.accent)
        }
        .task { await store.refresh() }
    }
}

/* --------------------------------- plans --------------------------------- */

struct PlansView: View {
    @EnvironmentObject private var store: AppStore
    @State private var picked: Plan?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    ForEach(store.plans) { plan in
                        Card {
                            HStack(alignment: .top) {
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(plan.period).font(.system(size: 16, weight: .semibold))
                                    Text("\(plan.days) days · \(plan.title)")
                                        .font(.system(size: 12))
                                        .foregroundStyle(Theme.muted)
                                    if let badge = plan.badge, !badge.isEmpty {
                                        Text(badge.uppercased())
                                            .font(.system(size: 10, weight: .bold))
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 3)
                                            .background(Capsule().fill(Theme.accent.opacity(0.18)))
                                            .foregroundStyle(Theme.accent)
                                    }
                                }
                                Spacer()
                                VStack(alignment: .trailing, spacing: 6) {
                                    Text(String(format: "$%.2f", plan.price_usd))
                                        .font(.system(size: 20, weight: .bold))
                                    Button("Choose") { picked = plan }
                                        .font(.system(size: 13, weight: .semibold))
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 7)
                                        .background(Capsule().fill(Theme.paper))
                                        .foregroundStyle(Theme.ink)
                                }
                            }
                            .foregroundStyle(Theme.paper)
                        }
                    }
                }
                .padding(20)
            }
            .screenBackground()
            .navigationTitle("Plans")
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .task { await store.refresh() }
        .alert("Store purchase", isPresented: Binding(
            get: { picked != nil },
            set: { if !$0 { picked = nil } }
        )) {
            Button("OK", role: .cancel) { picked = nil }
        } message: {
            Text("In the production build this opens StoreKit for \(picked?.period ?? "").")
        }
    }
}

/* -------------------------------- account -------------------------------- */

struct AccountView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    Card {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Subscription").font(.system(size: 11)).foregroundStyle(Theme.muted)
                            HStack(alignment: .firstTextBaseline, spacing: 6) {
                                Text("0").font(.system(size: 46, weight: .bold))
                                Text("days remaining").font(.system(size: 13)).foregroundStyle(Theme.muted)
                            }
                            Text("Demo account · no subscription attached")
                                .font(.system(size: 12))
                                .foregroundStyle(Theme.muted)
                        }
                        .foregroundStyle(Theme.paper)
                    }

                    Card {
                        VStack(alignment: .leading, spacing: 10) {
                            row("Email", "demo@airxway.com")
                            row("Provider", "Demo")
                            row("Devices", "0")
                            row("Protocols", "IKEv2 · OpenVPN · VLESS · REALITY · WireGuard · Amnezia")
                        }
                        .foregroundStyle(Theme.paper)
                    }

                    Button("Sign out") { store.signOut() }
                        .buttonStyle(PrimaryButtonStyle(filled: false))

                    Text("AirX · demo build")
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.muted)
                }
                .padding(20)
            }
            .screenBackground()
            .navigationTitle("Account")
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    private func row(_ title: String, _ value: String) -> some View {
        HStack(alignment: .top) {
            Text(title).font(.system(size: 13)).foregroundStyle(Theme.muted)
            Spacer()
            Text(value)
                .font(.system(size: 13, weight: .medium))
                .multilineTextAlignment(.trailing)
        }
    }
}
