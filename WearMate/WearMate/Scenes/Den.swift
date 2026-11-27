import SwiftUI

enum Passage: Hashable { case orders, saved, harbors }

struct Den: View {
    @Environment(Atelier.self) private var atelier
    @Environment(\.hue) private var hue
    @Environment(\.openURL) private var openURL
    @AppStorage("wm.boost") private var boost = false
    @AppStorage("wm.grand") private var grand = false
    @State private var path = NavigationPath()
    @State private var doc: Charter?
    @State private var leaving = false
    @State private var erasing = false
    @State private var erasingFinal = false
    @State private var askPass = false
    @State private var pass = ""
    @State private var fault: String?
    @State private var busy = false

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("My Account").font(.cut(.largeTitle, .bold)).foregroundStyle(hue.ink)
                        .accessibilityAddTraits(.isHeader)
                    Rule()
                    badge
                    group {
                        row("shippingbox.fill", "My Orders", count: atelier.dispatches.count) { atelier.demand { path.append(Passage.orders) } }
                        row("heart.fill", "Saved", count: atelier.hearts.count) { atelier.demand { path.append(Passage.saved) } }
                        row("house.fill", "Addresses", count: atelier.harbors.count) { atelier.demand { path.append(Passage.harbors) } }
                    }
                    caption("Display")
                    group {
                        flip("textformat.size", "Larger Text", $grand)
                        flip("circle.lefthalf.filled", "High Contrast", $boost)
                    }
                    caption("Help")
                    group {
                        row("phone.fill", "Call \(Charter.line)") { openURL(Charter.dial) }
                        row("info.circle.fill", "About") { doc = .about }
                        row("doc.text.fill", "Terms of Use") { doc = .terms }
                        row("hand.raised.fill", "Privacy Policy") { doc = .privacy }
                    }
                    if atelier.keys.inside {
                        Button("Sign Out") { leaving = true }.buttonStyle(Slab(quiet: true))
                        Button("Delete Account") { erasing = true }.buttonStyle(Slab(quiet: true, alarm: true))
                            .disabled(busy)
                    }
                    Text("Version \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")")
                        .font(.loom(.footnote, .medium)).foregroundStyle(hue.mute)
                        .frame(maxWidth: .infinity)
                }
                .padding(18)
            }
            .background(hue.canvas.ignoresSafeArea())
            .moored()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Passage.self) { p in
                switch p {
                case .orders: Dispatches()
                case .saved: Keepsakes()
                case .harbors: Harbors()
                }
            }
            .sheet(item: $doc) { CharterView(doc: $0) }
            .confirmationDialog("Sign out?", isPresented: $leaving, titleVisibility: .visible) {
                Button("Sign Out", role: .destructive) { path = NavigationPath(); atelier.keys.leave() }
            }
            .confirmationDialog("Delete account?", isPresented: $erasing, titleVisibility: .visible) {
                Button("Continue", role: .destructive) { erasingFinal = true }
            } message: {
                Text("Your account, addresses and favorites will be removed.")
            }
            .alert("This cannot be undone", isPresented: $erasingFinal) {
                Button("Cancel", role: .cancel) {}
                Button("Delete", role: .destructive) { erase(nil) }
            }
            .alert("Enter password", isPresented: $askPass) {
                SecureField("Password", text: $pass)
                Button("Cancel", role: .cancel) { pass = "" }
                Button("Delete", role: .destructive) { erase(pass); pass = "" }
            } message: {
                Text("Confirm it's you.")
            }
            .alert("Something went wrong", isPresented: Binding(get: { fault != nil }, set: { if !$0 { fault = nil } })) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(fault ?? "")
            }
            .onChange(of: atelier.keys.inside) { _, now in if !now { path = NavigationPath() } }
        }
    }

    private var badge: some View {
        VStack {
            HStack(spacing: 16) {
                Text(initials)
                    .font(.cut(.title, .bold))
                    .foregroundStyle(hue.onChalk)
                    .frame(width: 72, height: 72)
                    .background(hue.chalk, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    if atelier.keys.inside {
                        Text(atelier.keys.alias.isEmpty ? "Hello" : atelier.keys.alias).font(.cut(.title2, .bold)).foregroundStyle(hue.onNight)
                        Text(atelier.keys.email).font(.loom(.subheadline, .medium)).foregroundStyle(hue.onNight.opacity(0.8))
                    } else {
                        Text("Guest").font(.cut(.title2, .bold)).foregroundStyle(hue.onNight)
                        Button("Sign In") { atelier.demand {} }
                            .font(.loom(.headline, .bold))
                            .foregroundStyle(hue.chalk)
                            .frame(minHeight: 44)
                    }
                }
                Spacer(minLength: 0)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(hue.night, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .stitched(14, inset: 5, tint: hue.onNight.opacity(0.3))
    }

    private var initials: String {
        let src = atelier.keys.alias.isEmpty ? atelier.keys.email : atelier.keys.alias
        let parts = src.split(separator: " ").prefix(2).compactMap(\.first)
        return parts.isEmpty ? "WM" : String(parts).uppercased()
    }

    private func caption(_ t: String) -> some View {
        Text(t).font(.loom(.footnote, .heavy)).textCase(.uppercase).kerning(1.4)
            .foregroundStyle(hue.mute).padding(.leading, 4).padding(.bottom, -10)
            .accessibilityAddTraits(.isHeader)
    }

    private func group<C: View>(@ViewBuilder _ c: () -> C) -> some View {
        VStack(spacing: 0) { c() }
            .background(hue.slab, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(hue.seam, lineWidth: 1))
    }

    private func glyph(_ g: String) -> some View {
        Image(systemName: g).font(.system(size: 18, weight: .bold)).foregroundStyle(hue.tide)
            .frame(width: 42, height: 42).background(hue.tideSoft, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func row(_ g: String, _ t: String, count: Int? = nil, _ act: @escaping () -> Void) -> some View {
        Button(action: act) {
            HStack(spacing: 14) {
                glyph(g)
                Text(t).font(.loom(.headline, .semibold)).foregroundStyle(hue.ink)
                Spacer()
                if let count, count > 0, atelier.keys.inside {
                    Text("\(count)").font(.loom(.headline, .bold)).foregroundStyle(hue.mute)
                }
                Image(systemName: "chevron.right").font(.headline).foregroundStyle(hue.mute)
            }
            .padding(.horizontal, 16)
            .frame(minHeight: 64)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func flip(_ g: String, _ t: String, _ on: Binding<Bool>) -> some View {
        Toggle(isOn: on) {
            HStack(spacing: 14) {
                glyph(g)
                Text(t).font(.loom(.headline, .semibold)).foregroundStyle(hue.ink)
            }
        }
        .padding(.horizontal, 16)
        .frame(minHeight: 64)
    }

    private func erase(_ password: String?) {
        busy = true
        Task {
            do {
                try await atelier.eraseAccount(pass: password)
                path = NavigationPath()
            } catch {
                if Keyring.needsFresh(error), password == nil {
                    askPass = true
                } else {
                    fault = Keyring.plain(error)
                }
            }
            busy = false
        }
    }
}
