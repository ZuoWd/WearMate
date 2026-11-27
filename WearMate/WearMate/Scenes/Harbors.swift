import SwiftUI

struct Harbors: View {
    @Environment(Atelier.self) private var atelier
    @Environment(\.hue) private var hue
    @State private var draft: Harbor?
    @State private var doomed: Harbor?

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                if atelier.harbors.isEmpty { Hollow(glyph: "house", title: "No saved addresses") }
                ForEach(atelier.harbors) { h in
                    Pane {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text(h.name).font(.cut(.title3, .bold)).foregroundStyle(hue.ink)
                                if h.primary {
                                    Text("Default").font(.loom(.footnote, .bold)).foregroundStyle(hue.onTide)
                                        .padding(.horizontal, 10).padding(.vertical, 5).background(hue.tide, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                                }
                            }
                            Text(h.phone).font(.loom(.body, .medium)).foregroundStyle(hue.mute)
                            Text(h.oneLine).font(.loom(.body)).foregroundStyle(hue.mute)
                            HStack(spacing: 12) {
                                Button("Edit") { draft = h }.buttonStyle(Slab(quiet: true))
                                Button("Delete") { doomed = h }.buttonStyle(Slab(quiet: true, alarm: true))
                            }
                            .padding(.top, 4)
                        }
                    }
                }
            }
            .padding(18)
        }
        .background(hue.canvas.ignoresSafeArea())
        .navigationTitle("Addresses")
        .toolbar(.visible, for: .navigationBar)
        .safeAreaInset(edge: .bottom) {
            Button {
                draft = Harbor(uid: UUID(), name: "", phone: "", street: "", city: "", zip: "", primary: atelier.harbors.isEmpty)
            } label: {
                Label("Add Address", systemImage: "plus")
            }
            .buttonStyle(Slab())
            .actionBar()
        }
        .berthed()
        .sheet(item: $draft) { HarborForm(seed: $0) }
        .confirmationDialog("Delete address?", isPresented: Binding(get: { doomed != nil }, set: { if !$0 { doomed = nil } }), titleVisibility: .visible) {
            Button("Delete", role: .destructive) { if let d = doomed { withAnimation { atelier.dropHarbor(d) } } }
        }
    }
}

struct HarborForm: View {
    let seed: Harbor
    @Environment(Atelier.self) private var atelier
    @Environment(\.hue) private var hue
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var phone = ""
    @State private var street = ""
    @State private var city = ""
    @State private var zip = ""
    @State private var primary = false

    private var ready: Bool {
        [name, phone, street, city].allSatisfy { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    Well(title: "Full name", text: $name, content: .name)
                    Well(title: "Phone", text: $phone, kind: .phonePad, content: .telephoneNumber)
                    Well(title: "Street address", text: $street, content: .fullStreetAddress)
                    Well(title: "City", text: $city, content: .addressCity)
                    Well(title: "ZIP", text: $zip, kind: .numberPad, content: .postalCode)
                    Toggle(isOn: $primary) {
                        Text("Default address").font(.loom(.headline, .semibold)).foregroundStyle(hue.ink)
                    }
                    .frame(minHeight: 52)
                    Button("Save") {
                        let t = { (s: String) in s.trimmingCharacters(in: .whitespacesAndNewlines) }
                        atelier.keepHarbor(Harbor(uid: seed.uid, name: t(name), phone: t(phone), street: t(street), city: t(city), zip: t(zip), primary: primary))
                        dismiss()
                    }
                    .buttonStyle(Slab())
                    .disabled(!ready)
                    .padding(.top, 8)
                }
                .padding(20)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(hue.canvas.ignoresSafeArea())
            .navigationTitle(seed.name.isEmpty ? "New Address" : "Edit Address")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            }
            .onAppear {
                name = seed.name; phone = seed.phone; street = seed.street; city = seed.city; zip = seed.zip; primary = seed.primary
            }
        }
    }
}
