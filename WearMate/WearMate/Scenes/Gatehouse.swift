import SwiftUI
import UIKit

struct Gatehouse: View {
    @Environment(Atelier.self) private var atelier
    @Environment(\.hue) private var hue
    @Environment(\.dismiss) private var dismiss
    @State private var fresh = false
    @State private var name = ""
    @State private var mail = ""
    @State private var pass = ""
    @State private var busy = false
    @State private var fault: String?
    @State private var doc: Charter?

    private var ready: Bool {
        mail.contains("@") && pass.count >= 6 && (!fresh || !name.trimmingCharacters(in: .whitespaces).isEmpty)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    emblem
                    toggle
                    VStack(spacing: 14) {
                        if fresh { Well(title: "Name", text: $name, content: .name) }
                        Well(title: "Email", text: $mail, kind: .emailAddress, content: .emailAddress)
                        Well(title: "Password", text: $pass, secret: true, content: fresh ? .newPassword : .password)
                    }
                    if let fault { banner(fault, hue.ember, "exclamationmark.triangle.fill") }
                    Button {
                        go()
                    } label: {
                        if busy { ProgressView().tint(hue.onTide) } else { Text(fresh ? "Create Account" : "Sign In") }
                    }
                    .buttonStyle(Slab())
                    .disabled(!ready || busy)
                    Consent(doc: $doc).padding(.top, 4)
                }
                .padding(22)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(hue.canvas.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark").font(.headline.weight(.bold)).frame(width: 44, height: 44)
                    }
                    .accessibilityLabel("Close")
                }
            }
            .sheet(item: $doc) { CharterView(doc: $0) }
            .animation(.snappy, value: fresh)
            .animation(.snappy, value: fault)
        }
        .interactiveDismissDisabled(busy)
    }

    private var emblem: some View {
        VStack(spacing: 12) {
            Group {
                if let img = UIImage(named: "crest") {
                    Image(uiImage: img).resizable().scaledToFill()
                } else {
                    Image(systemName: "figure.arms.open").font(.system(size: 44, weight: .bold)).foregroundStyle(hue.onTide)
                        .frame(maxWidth: .infinity, maxHeight: .infinity).background(hue.tide)
                }
            }
            .frame(width: 96, height: 96)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .accessibilityHidden(true)
            Text(fresh ? "Join WearMate" : "Welcome back").font(.cut(.largeTitle, .bold)).foregroundStyle(hue.ink)
                .accessibilityAddTraits(.isHeader)
        }
        .padding(.top, 8)
    }

    private var toggle: some View {
        HStack(spacing: 6) {
            ForEach([false, true], id: \.self) { f in
                Button {
                    fresh = f; fault = nil
                } label: {
                    Text(f ? "Create Account" : "Sign In")
                        .font(.loom(.headline, .bold))
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .foregroundStyle(fresh == f ? hue.onNight : hue.ink)
                        .background(fresh == f ? hue.night : .clear, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(fresh == f ? .isSelected : [])
            }
        }
        .padding(5)
        .background(hue.slab, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(hue.ink.opacity(0.35), lineWidth: 1.5))
    }

    private func banner(_ text: String, _ tint: Color, _ glyph: String) -> some View {
        Label(text, systemImage: glyph)
            .font(.loom(.headline, .semibold))
            .foregroundStyle(tint)
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func go() {
        busy = true; fault = nil
        Task {
            do {
                if fresh { try await atelier.keys.enroll(name, mail, pass) } else { try await atelier.keys.enter(mail, pass) }
                busy = false
                dismiss()
            } catch {
                busy = false
                fault = Keyring.plain(error)
            }
        }
    }
}
