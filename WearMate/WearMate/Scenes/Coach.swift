import SwiftUI
import AVFoundation

struct CoachRun: Hashable { let swatch: Swatch }

struct CoachPicker: View {
    @Environment(Atelier.self) private var atelier
    @Environment(\.hue) private var hue
    @State private var kind: Kind?

    private var list: [Swatch] {
        atelier.swatches.filter { !$0.steps.isEmpty && (kind == nil || $0.kind == kind) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Pick the item you are putting on. Steps are read aloud, one at a time.")
                    .font(.loom(.headline, .medium)).foregroundStyle(hue.mute)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        Chip(title: "All", glyph: nil, lit: kind == nil) { kind = nil }
                        ForEach(Kind.allCases) { k in
                            Chip(title: k.title, glyph: k.glyph, lit: kind == k) { kind = k }
                        }
                    }
                    .padding(.vertical, 6)
                }
                ForEach(list) { s in
                    NavigationLink(value: CoachRun(swatch: s)) { row(s) }.buttonStyle(.plain)
                }
            }
            .padding(18)
        }
        .background(hue.canvas.ignoresSafeArea())
        .berthed()
        .navigationTitle("Dressing Coach")
        .toolbar(.visible, for: .navigationBar)
    }

    private func row(_ s: Swatch) -> some View {
        HStack(spacing: 14) {
            SwatchArt(swatch: s, corner: 10).frame(width: 64, height: 64)
            VStack(alignment: .leading, spacing: 4) {
                Text(s.title).font(.loom(.headline, .semibold)).foregroundStyle(hue.ink)
                    .multilineTextAlignment(.leading)
                Text("\(s.steps.count) steps · ~\(s.minutes) min · \(s.assist.title)")
                    .font(.loom(.subheadline, .medium)).foregroundStyle(hue.mute)
            }
            Spacer(minLength: 0)
            Image(systemName: "play.circle.fill").font(.title).foregroundStyle(hue.tide)
        }
        .padding(12)
        .background(hue.slab, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityHint("Starts the dressing guide")
    }
}

@MainActor
final class Voice {
    static let shared = Voice()
    private let synth = AVSpeechSynthesizer()

    func say(_ text: String) {
        // Let VoiceOver read the screen instead of talking over it.
        guard !UIAccessibility.isVoiceOverRunning else { return }
        synth.stopSpeaking(at: .immediate)
        // Speak even with the ring/silent switch off; duck any music.
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        let u = AVSpeechUtterance(string: text)
        u.rate = AVSpeechUtteranceDefaultSpeechRate * 0.85
        u.voice = AVSpeechSynthesisVoice(language: "en-US")
        synth.speak(u)
    }

    func hush() { synth.stopSpeaking(at: .immediate) }
}

struct DressCoach: View {
    let swatch: Swatch
    @Environment(\.hue) private var hue
    @Environment(\.dismiss) private var dismiss
    @AppStorage("wm.coach.voice") private var voice = true
    @State private var at = 0
    @State private var began = Date()
    @State private var ended: Date?

    private var done: Bool { ended != nil }
    private var steps: [String] { swatch.steps }

    var body: some View {
        VStack(spacing: 20) {
            HStack {
                Text(done ? "All done" : "Step \(at + 1) of \(steps.count)")
                    .font(.loom(.headline, .heavy)).foregroundStyle(hue.mute)
                Spacer()
                clock
            }
            progress
            Spacer(minLength: 0)
            if done { finish } else { stepCard }
            Spacer(minLength: 0)
            controls
        }
        .padding(18)
        .background(hue.canvas.ignoresSafeArea())
        .berthed()
        .navigationTitle(swatch.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { voice.toggle(); if !voice { Voice.shared.hush() } else { speak() } } label: {
                    Image(systemName: voice ? "speaker.wave.2.fill" : "speaker.slash.fill")
                        .frame(minWidth: 44, minHeight: 44)
                }
                .accessibilityLabel(voice ? "Turn voice off" : "Turn voice on")
            }
        }
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
            speak()
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
            Voice.shared.hush()
        }
        .sensoryFeedback(.selection, trigger: at)
        .sensoryFeedback(.success, trigger: done)
    }

    private var clock: some View {
        TimelineView(.periodic(from: began, by: 1)) { ctx in
            let secs = Int((ended ?? ctx.date).timeIntervalSince(began))
            Label(String(format: "%d:%02d", secs / 60, secs % 60), systemImage: "timer")
                .font(.loom(.headline, .bold)).monospacedDigit().foregroundStyle(hue.tide)
                .accessibilityLabel("Time \(secs / 60) minutes \(secs % 60) seconds")
        }
    }

    private var progress: some View {
        HStack(spacing: 6) {
            ForEach(steps.indices, id: \.self) { i in
                Capsule().fill(done || i <= at ? hue.chalk : hue.seam).frame(height: 8)
            }
        }
        .accessibilityHidden(true)
    }

    private var stepCard: some View {
        VStack(spacing: 18) {
            Text("\(at + 1)")
                .font(.cut(.largeTitle, .bold)).foregroundStyle(hue.onChalk)
                .frame(width: 84, height: 84)
                .background(hue.chalk, in: Circle())
                .accessibilityHidden(true)
            Text(steps[at])
                .font(.cut(.largeTitle, .bold)).foregroundStyle(hue.onNight)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Button { speak() } label: {
                Label("Repeat", systemImage: "arrow.counterclockwise").font(.loom(.headline, .bold))
                    .frame(minHeight: 44)
            }
            .foregroundStyle(hue.chalk)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(hue.night, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .stitched(20, inset: 6, tint: hue.onNight.opacity(0.3))
        .id(at)
        .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .opacity))
    }

    private var finish: some View {
        VStack(spacing: 14) {
            Image(systemName: "checkmark.seal.fill").font(.system(size: 64, weight: .bold)).foregroundStyle(hue.leaf)
            Text("Nicely done").font(.cut(.largeTitle, .bold)).foregroundStyle(hue.ink)
            if let ended {
                let secs = Int(ended.timeIntervalSince(began))
                Text("Took \(secs / 60) min \(secs % 60) s. Take all the time you need.")
                    .font(.loom(.title3, .medium)).foregroundStyle(hue.mute).multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private var controls: some View {
        HStack(spacing: 12) {
            if done {
                Button("Again") { restart() }.buttonStyle(Slab(quiet: true))
                Button("Close") { dismiss() }.buttonStyle(Slab())
            } else {
                Button("Back") { move(-1) }.buttonStyle(Slab(quiet: true)).disabled(at == 0)
                Button(at == steps.count - 1 ? "Finish" : "Next") { move(1) }.buttonStyle(Slab())
            }
        }
    }

    private func move(_ d: Int) {
        if d > 0, at == steps.count - 1 {
            withAnimation(.snappy) { ended = Date() }
            if voice { Voice.shared.say("All done. Nicely done.") }
            return
        }
        withAnimation(.snappy) { at = min(max(0, at + d), steps.count - 1) }
        speak()
    }

    private func restart() {
        withAnimation(.snappy) { at = 0; ended = nil; began = Date() }
        speak()
    }

    private func speak() {
        guard voice, !done, steps.indices.contains(at) else { return }
        Voice.shared.say("Step \(at + 1). \(steps[at])")
    }
}
