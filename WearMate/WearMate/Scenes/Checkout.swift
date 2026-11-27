import SwiftUI

struct Checkout: View {
    @Binding var berth: Berth
    @Environment(Atelier.self) private var atelier
    @Environment(\.hue) private var hue
    @Environment(\.dismiss) private var dismiss
    @State private var pick: UUID?
    @State private var name = ""
    @State private var phone = ""
    @State private var street = ""
    @State private var city = ""
    @State private var zip = ""
    @State private var note = ""
    @State private var keep = true
    @State private var sure = false
    @State private var done: Dispatch?

    private var chosen: Harbor? { atelier.harbors.first { $0.uid == pick } }

    private var ready: Bool {
        if chosen != nil { return true }
        return [name, phone, street, city].allSatisfy { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Promise()
                if !atelier.harbors.isEmpty {
                    Heading("Deliver to")
                    ForEach(atelier.harbors) { h in
                        option(h.name, "\(h.phone)\n\(h.oneLine)", pick == h.uid) { pick = h.uid }
                    }
                    option("New address", nil, pick == nil) { pick = nil }
                }
                if chosen == nil {
                    VStack(spacing: 14) {
                        Well(title: "Full name", text: $name, content: .name)
                        Well(title: "Phone", text: $phone, kind: .phonePad, content: .telephoneNumber)
                        Well(title: "Street address", text: $street, content: .fullStreetAddress)
                        HStack(spacing: 12) {
                            Well(title: "City", text: $city, content: .addressCity)
                            Well(title: "ZIP", text: $zip, kind: .numberPad, content: .postalCode).frame(maxWidth: 130)
                        }
                        Toggle(isOn: $keep) {
                            Text("Save address").font(.loom(.headline, .semibold)).foregroundStyle(hue.ink)
                        }
                        .frame(minHeight: 52)
                    }
                }
                Well(title: "Notes, sizing or special needs", text: $note, lines: true)
                Pane {
                    HStack {
                        Text("Pay on delivery").font(.loom(.title3, .bold))
                        Spacer()
                        Text(atelier.bagTotal.tag).font(.cut(.title, .bold))
                    }
                    .foregroundStyle(hue.ink)
                    .accessibilityElement(children: .combine)
                }
                .stitched(14, inset: 5)
            }
            .padding(18)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(hue.canvas.ignoresSafeArea())
        .navigationTitle("Checkout")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .safeAreaInset(edge: .bottom) {
            Button("Confirm Order") { sure = true }
                .buttonStyle(Slab())
                .disabled(!ready)
                .actionBar()
        }
        .berthed()
        .alert("Confirm order?", isPresented: $sure) {
            Button("Cancel", role: .cancel) {}
            Button("Confirm") { commit() }
        } message: {
            Text("Free shipping. Pay \(atelier.bagTotal.tag) on delivery.")
        }
        .fullScreenCover(item: $done) { d in
            Receipt(dispatch: d) {
                done = nil
                dismiss()
                berth = .shop
            }
        }
        .onAppear { if pick == nil { pick = atelier.harbors.first(where: \.primary)?.uid ?? atelier.harbors.first?.uid } }
    }

    private func option(_ title: String, _ detail: String?, _ on: Bool, _ act: @escaping () -> Void) -> some View {
        Button(action: act) {
            HStack(alignment: .top, spacing: 14) {
                Image(systemName: on ? "checkmark.square.fill" : "square")
                    .font(.title2).foregroundStyle(on ? hue.tide : hue.mute)
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.loom(.headline, .bold)).foregroundStyle(hue.ink)
                    if let detail { Text(detail).font(.loom(.subheadline)).foregroundStyle(hue.mute) }
                }
                Spacer(minLength: 0)
            }
            .padding(16)
            .frame(minHeight: 60)
            .background(hue.slab, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(on ? hue.tide : hue.seam, lineWidth: on ? 2.5 : 1))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func commit() {
        let t = { (s: String) in s.trimmingCharacters(in: .whitespacesAndNewlines) }
        let h = chosen ?? Harbor(uid: UUID(), name: t(name), phone: t(phone), street: t(street), city: t(city), zip: t(zip), primary: false)
        if chosen == nil, keep { atelier.keepHarbor(h) }
        done = atelier.place(name: h.name, phone: h.phone, address: h.oneLine, note: t(note))
    }
}

struct Receipt: View {
    let dispatch: Dispatch
    let close: () -> Void
    @Environment(\.hue) private var hue
    @Environment(\.openURL) private var openURL
    @State private var pop = false

    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 88, weight: .bold))
                    .foregroundStyle(hue.leaf)
                    .scaleEffect(pop ? 1 : 0.4)
                    .opacity(pop ? 1 : 0)
                    .padding(.top, 40)
                    .accessibilityHidden(true)
                Text("Order placed").font(.cut(.largeTitle, .bold)).foregroundStyle(hue.ink)
                Text("No. \(dispatch.ref)").font(.cut(.title3, .semibold)).monospacedDigit().foregroundStyle(hue.mute)
                Promise()
                Pane {
                    VStack(alignment: .leading, spacing: 10) {
                        Label("We will call you to confirm.", systemImage: "phone.fill")
                        Label("Pay \(dispatch.total.tag) when it arrives.", systemImage: "banknote.fill")
                    }
                    .font(.loom(.headline, .semibold)).foregroundStyle(hue.ink)
                }
                Button {
                    openURL(Charter.dial)
                } label: {
                    Label("Call \(Charter.line)", systemImage: "phone.circle.fill")
                }
                .buttonStyle(Slab(quiet: true))
                Button("Done", action: close).buttonStyle(Slab())
            }
            .padding(22)
        }
        .background(hue.canvas.ignoresSafeArea())
        .onAppear { withAnimation(.spring(response: 0.5, dampingFraction: 0.6).delay(0.1)) { pop = true } }
        .sensoryFeedback(.success, trigger: pop)
    }
}
