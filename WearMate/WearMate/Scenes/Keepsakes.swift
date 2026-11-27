import SwiftUI

struct Keepsakes: View {
    @Environment(Atelier.self) private var atelier
    @Environment(\.hue) private var hue
    @Environment(\.dynamicTypeSize) private var type

    private var kept: [Swatch] { atelier.swatches.filter { atelier.hearts.contains($0.code) } }

    var body: some View {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if !atelier.keys.inside {
                        Hollow(glyph: "heart", title: "Sign in to save favorites")
                        Button("Sign In") { atelier.demand {} }.buttonStyle(Slab())
                    } else if kept.isEmpty {
                        Hollow(glyph: "heart", title: "No favorites yet")
                    } else {
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 14, alignment: .top), count: type.isAccessibilitySize ? 1 : 2), spacing: 16) {
                            ForEach(kept) { s in
                                NavigationLink(value: s) { Tile(swatch: s) }.buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(18)
            }
            .background(hue.canvas.ignoresSafeArea())
            .berthed()
            .navigationTitle("Saved")
            .toolbar(.visible, for: .navigationBar)
            .navigationDestination(for: Swatch.self) { SwatchSheet(swatch: $0) }
    }
}

struct Dispatches: View {
    @Environment(Atelier.self) private var atelier
    @Environment(\.hue) private var hue

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                if atelier.dispatches.isEmpty {
                    Hollow(glyph: "shippingbox", title: "No orders yet")
                }
                ForEach(atelier.dispatches) { d in
                    NavigationLink { DispatchView(uid: d.uid) } label: { card(d) }
                        .buttonStyle(.plain)
                }
            }
            .padding(18)
        }
        .background(hue.canvas.ignoresSafeArea())
        .berthed()
        .navigationTitle("Orders")
        .toolbar(.visible, for: .navigationBar)
    }

    private func card(_ d: Dispatch) -> some View {
        Pane {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    StageBadge(stage: d.stage)
                    Spacer()
                    Image(systemName: "chevron.right").font(.headline).foregroundStyle(hue.mute)
                }
                Text(d.parcels.map(\.title).joined(separator: ", "))
                    .font(.cut(.headline, .semibold)).foregroundStyle(hue.ink).lineLimit(2)
                HStack {
                    Text(d.added.formatted(date: .abbreviated, time: .omitted))
                    Spacer()
                    Text(d.total.tag).font(.cut(.title3, .bold)).foregroundStyle(hue.ink)
                }
                .font(.loom(.subheadline, .medium)).foregroundStyle(hue.mute)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

struct StageBadge: View {
    let stage: Stage
    @Environment(\.hue) private var hue
    var body: some View {
        let c = stage == .done ? hue.leaf : hue.tide
        Label(stage.title, systemImage: stage.glyph)
            .font(.loom(.subheadline, .bold))
            .foregroundStyle(c)
            .padding(.horizontal, 12).padding(.vertical, 8)
            .background(c.opacity(0.12), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}

struct DispatchView: View {
    let uid: UUID
    @Environment(Atelier.self) private var atelier
    @Environment(\.hue) private var hue
    @Environment(\.openURL) private var openURL
    @State private var ask = false

    var body: some View {
        if let d = atelier.dispatches.first(where: { $0.uid == uid }) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    track(d.stage)
                    Promise()
                    Pane {
                        VStack(alignment: .leading, spacing: 14) {
                            ForEach(d.parcels, id: \.self) { p in
                                HStack(alignment: .top) {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(p.title).font(.loom(.headline, .semibold)).foregroundStyle(hue.ink)
                                        Text("\(p.size) · \(p.shade) · ×\(p.qty)").font(.loom(.subheadline)).foregroundStyle(hue.mute)
                                    }
                                    Spacer()
                                    Text((p.price * Double(p.qty)).tag).font(.loom(.headline, .bold)).foregroundStyle(hue.ink)
                                }
                                .accessibilityElement(children: .combine)
                            }
                            Rule()
                            HStack {
                                Text("Pay on delivery").font(.loom(.title3, .bold))
                                Spacer()
                                Text(d.total.tag).font(.cut(.title, .bold))
                            }
                            .foregroundStyle(hue.ink)
                            .accessibilityElement(children: .combine)
                        }
                    }
                    Pane {
                        VStack(alignment: .leading, spacing: 10) {
                            Label(d.name, systemImage: "person.fill")
                            Label(d.phone, systemImage: "phone.fill")
                            Label(d.address, systemImage: "house.fill")
                            if !d.note.isEmpty { Label(d.note, systemImage: "text.bubble.fill") }
                            Label(d.ref, systemImage: "number")
                        }
                        .font(.loom(.body, .medium)).foregroundStyle(hue.ink)
                    }
                    Button { openURL(Charter.dial) } label: {
                        Label("Call \(Charter.line)", systemImage: "phone.fill")
                    }
                    .buttonStyle(Slab(quiet: true))
                    if d.stage != .done {
                        Button("I Received It") { ask = true }.buttonStyle(Slab())
                    }
                }
                .padding(18)
            }
            .background(hue.canvas.ignoresSafeArea())
            .berthed()
            .navigationTitle("Order")
            .navigationBarTitleDisplayMode(.inline)
            .alert("Mark as received?", isPresented: $ask) {
                Button("Cancel", role: .cancel) {}
                Button("Confirm") { atelier.settle(d) }
            }
        }
    }

    private func track(_ s: Stage) -> some View {
        HStack(spacing: 0) {
            ForEach(Stage.allCases, id: \.self) { x in
                VStack(spacing: 8) {
                    Image(systemName: x.glyph)
                        .font(.title2)
                        .frame(width: 54, height: 54)
                        .foregroundStyle(x.rawValue <= s.rawValue ? hue.onChalk : hue.mute)
                        .background(x.rawValue <= s.rawValue ? hue.chalk : hue.slab, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(x.rawValue <= s.rawValue ? .clear : hue.seam, style: StrokeStyle(lineWidth: 1.5, dash: [4, 3])))
                    Text(x.title).font(.loom(.caption, .bold)).foregroundStyle(hue.ink)
                        .multilineTextAlignment(.center).lineLimit(2)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Status: \(s.title)")
    }
}
