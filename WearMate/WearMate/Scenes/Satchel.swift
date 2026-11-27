import SwiftUI

struct Satchel: View {
    @Binding var berth: Berth
    @Environment(Atelier.self) private var atelier
    @Environment(\.hue) private var hue
    @State private var checkout = false
    @State private var doomed: Line?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Your Bag").font(.cut(.largeTitle, .bold)).foregroundStyle(hue.ink)
                        .accessibilityAddTraits(.isHeader)
                    Rule()
                    Promise()
                    if atelier.lines.isEmpty {
                        Hollow(glyph: "bag", title: "Your bag is empty")
                        Button("Start Shopping") { berth = .shop }.buttonStyle(Slab(quiet: true))
                    } else {
                        ForEach(atelier.lines) { l in
                            if let s = atelier.swatch(l.code) { row(l, s) }
                        }
                        ledger
                    }
                }
                .padding(18)
            }
            .background(hue.canvas.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .safeAreaInset(edge: .bottom) {
                if !atelier.lines.isEmpty {
                    Button {
                        atelier.demand { checkout = true }
                    } label: {
                        Label("Place Order", systemImage: "checkmark.circle.fill")
                    }
                    .buttonStyle(Slab())
                    .actionBar()
                }
            }
            .moored()
            .navigationDestination(isPresented: $checkout) { Checkout(berth: $berth) }
            .confirmationDialog("Remove item?", isPresented: Binding(get: { doomed != nil }, set: { if !$0 { doomed = nil } }), titleVisibility: .visible) {
                Button("Remove", role: .destructive) { if let d = doomed { withAnimation { atelier.tune(d, 0) } } }
            }
        }
    }

    private func row(_ l: Line, _ s: Swatch) -> some View {
        Pane(pad: 12) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top, spacing: 14) {
                    SwatchArt(swatch: s, corner: 16).frame(width: 92, height: 92)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(s.title).font(.cut(.headline, .semibold)).foregroundStyle(hue.ink)
                            .fixedSize(horizontal: false, vertical: true)
                        Text([l.size, l.shade].filter { !$0.isEmpty }.joined(separator: " · "))
                            .font(.loom(.subheadline, .medium)).foregroundStyle(hue.mute)
                        Text((s.price * Double(l.qty)).tag).font(.cut(.title3, .bold)).foregroundStyle(hue.ink)
                    }
                    Spacer(minLength: 0)
                }
                .accessibilityElement(children: .combine)
                HStack {
                    Button { doomed = l } label: {
                        Label("Remove", systemImage: "trash").font(.loom(.headline, .semibold))
                            .frame(minHeight: 52).padding(.horizontal, 14)
                    }
                    .foregroundStyle(hue.ember)
                    .accessibilityLabel("Remove \(s.title)")
                    Spacer()
                    Tally(value: Binding(get: { l.qty }, set: { atelier.tune(l, $0) }), label: "Quantity of \(s.title)")
                }
            }
        }
    }

    private var ledger: some View {
        Pane {
            VStack(spacing: 12) {
                pair("Items", atelier.bagTotal.tag)
                pair("Shipping", "Free")
                Rule()
                pair("Pay on delivery", atelier.bagTotal.tag, loud: true)
            }
        }
        .stitched(14, inset: 5)
    }

    private func pair(_ k: String, _ v: String, loud: Bool = false) -> some View {
        HStack {
            Text(k).font(.loom(loud ? .title3 : .body, loud ? .bold : .medium))
            Spacer()
            Text(v).font(loud ? .cut(.title, .bold) : .loom(.body, .bold))
        }
        .foregroundStyle(loud ? hue.ink : hue.mute)
        .accessibilityElement(children: .combine)
    }
}
