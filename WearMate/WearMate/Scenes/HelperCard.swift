import SwiftUI

/// Large-print card a person can hand to a carer, nurse or shop assistant.
/// Stored only on this device.
struct HelperCard: View {
    @Environment(\.hue) private var hue
    @AppStorage("wm.card.name") private var name = ""
    @AppStorage("wm.card.about") private var about = ""
    @AppStorage("wm.card.needs") private var needsRaw = ""
    @AppStorage("wm.card.tips") private var tips = ""
    @AppStorage("wm.card.contact") private var contact = ""
    @AppStorage("wm.card.phone") private var phone = ""
    @State private var showing = false

    private var needs: Set<Need> {
        Set(needsRaw.split(separator: "|").compactMap { Need(rawValue: String($0)) })
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Fill this in once. Show it full screen when someone helps you dress or shop.")
                    .font(.loom(.headline, .medium)).foregroundStyle(hue.mute)
                Well(title: "My name", text: $name, content: .name)
                Well(title: "About me (e.g. left side weak after stroke)", text: $about, lines: true)
                Heading("I find it hard to")
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 160), spacing: 10)], spacing: 10) {
                    ForEach(Need.allCases) { n in
                        NeedTile(need: n, lit: needs.contains(n)) { flip(n) }
                    }
                }
                Well(title: "How to help me (e.g. weaker arm in first)", text: $tips, lines: true)
                Heading("Emergency contact")
                Well(title: "Contact name", text: $contact)
                Well(title: "Contact phone", text: $phone, kind: .phonePad, content: .telephoneNumber)
            }
            .padding(18)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(hue.canvas.ignoresSafeArea())
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button { showing = true } label: {
                Label("Show to helper", systemImage: "rectangle.expand.vertical")
            }
            .buttonStyle(Slab())
            .actionBar()
        }
        .berthed()
        .navigationTitle("Helper Card")
        .toolbar(.visible, for: .navigationBar)
        .fullScreenCover(isPresented: $showing) {
            HelperShow(name: name, about: about, needs: Need.allCases.filter(needs.contains), tips: tips, contact: contact, phone: phone)
        }
    }

    private func flip(_ n: Need) {
        var s = needs
        if s.contains(n) { s.remove(n) } else { s.insert(n) }
        needsRaw = Need.allCases.filter(s.contains).map(\.rawValue).joined(separator: "|")
    }
}

private struct HelperShow: View {
    let name: String
    let about: String
    let needs: [Need]
    let tips: String
    let contact: String
    let phone: String
    @Environment(\.hue) private var hue
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    private var dial: URL? {
        let digits = phone.filter { $0.isNumber || $0 == "+" }
        return digits.isEmpty ? nil : URL(string: "tel:\(digits)")
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Text("Hello, I may need a little help.")
                    .font(.cut(.title, .bold)).foregroundStyle(hue.chalk)
                if !name.isEmpty {
                    Text("My name is \(name).").font(.cut(.largeTitle, .bold)).foregroundStyle(hue.onNight)
                }
                if !about.isEmpty { block("About me", about) }
                if !needs.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        label("I find it hard to")
                        ForEach(needs) { n in
                            Label(n.title, systemImage: n.glyph)
                                .font(.loom(.title2, .bold)).foregroundStyle(hue.onNight)
                        }
                    }
                }
                if !tips.isEmpty { block("How you can help", tips) }
                if !contact.isEmpty || !phone.isEmpty {
                    block("If needed, please call", [contact, phone].filter { !$0.isEmpty }.joined(separator: "\n"))
                    if let dial {
                        Button { openURL(dial) } label: {
                            Label("Call \(contact.isEmpty ? phone : contact)", systemImage: "phone.fill")
                        }
                        .buttonStyle(Slab())
                    }
                }
                Text("Thank you.").font(.cut(.title, .bold)).foregroundStyle(hue.chalk)
            }
            .padding(.horizontal, 24)
            .padding(.top, 6)
            .padding(.bottom, 24)
        }
        .background(hue.night.ignoresSafeArea())
        .safeAreaInset(edge: .top, spacing: 0) {
            HStack {
                Spacer(minLength: 0)
                Button { dismiss() } label: {
                    Image(systemName: "xmark").font(.title2.weight(.bold))
                        .frame(width: 56, height: 56)
                        .foregroundStyle(hue.onChalk)
                        .background(hue.chalk, in: Circle())
                }
                .accessibilityLabel("Close")
            }
            .padding(.horizontal, 16)
            .padding(.top, 6)
            .background(hue.night)
        }
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
    }

    private func label(_ t: String) -> some View {
        Text(t).font(.loom(.headline, .heavy)).textCase(.uppercase).kerning(1.2)
            .foregroundStyle(hue.onNight.opacity(0.75)).accessibilityAddTraits(.isHeader)
    }

    private func block(_ k: String, _ v: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            label(k)
            Text(v).font(.loom(.title2, .semibold)).foregroundStyle(hue.onNight)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
