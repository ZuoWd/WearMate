import SwiftUI

enum Kit: Hashable, CaseIterable {
    case sizer, coach, card

    var title: String {
        switch self {
        case .sizer: "Size Finder"
        case .coach: "Dressing Coach"
        case .card: "Helper Card"
        }
    }

    var blurb: String {
        switch self {
        case .sizer: "Enter your measurements and get a size, with room for easier dressing."
        case .coach: "Step-by-step dressing guide read aloud, with a gentle timer."
        case .card: "A large-print card that tells helpers how to assist you."
        }
    }

    var glyph: String {
        switch self {
        case .sizer: "ruler.fill"
        case .coach: "figure.dress.line.vertical.figure"
        case .card: "person.text.rectangle.fill"
        }
    }
}

/// Tools tab. Everything here runs on device with no account needed.
struct Toolkit: View {
    @Environment(\.hue) private var hue
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Tools").font(.cut(.largeTitle, .bold)).foregroundStyle(hue.ink)
                        .accessibilityAddTraits(.isHeader)
                    Rule()
                    ForEach(Kit.allCases, id: \.self) { k in
                        NavigationLink(value: k) { card(k) }.buttonStyle(.plain)
                    }
                }
                .padding(18)
            }
            .background(hue.canvas.ignoresSafeArea())
            .moored()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Kit.self) { k in
                switch k {
                case .sizer: SizeFinder()
                case .coach: CoachPicker()
                case .card: HelperCard()
                }
            }
            .navigationDestination(for: Swatch.self) { SwatchSheet(swatch: $0) }
            .navigationDestination(for: CoachRun.self) { DressCoach(swatch: $0.swatch) }
        }
    }

    private func card(_ k: Kit) -> some View {
        HStack(spacing: 16) {
            Image(systemName: k.glyph)
                .font(.system(size: 26, weight: .semibold))
                .foregroundStyle(hue.onChalk)
                .frame(width: 60, height: 60)
                .background(hue.chalk, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            VStack(alignment: .leading, spacing: 4) {
                Text(k.title).font(.cut(.title3, .bold)).foregroundStyle(hue.ink)
                Text(k.blurb).font(.loom(.subheadline, .medium)).foregroundStyle(hue.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").font(.headline).foregroundStyle(hue.mute)
        }
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 92, alignment: .leading)
        .background(hue.slab, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .stitched(14, inset: 5)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityHint(k.blurb)
    }
}

/// Large +/- stepper; avoids fine slider control.
struct Dial: View {
    let title: String
    @Binding var value: Int
    let range: ClosedRange<Int>
    let unit: String
    @Environment(\.hue) private var hue

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.loom(.headline, .semibold)).foregroundStyle(hue.ink)
                Text("\(value) \(unit)").font(.cut(.title2, .bold)).monospacedDigit().foregroundStyle(hue.tide)
            }
            Spacer(minLength: 0)
            knob("minus", value > range.lowerBound) { value = max(range.lowerBound, value - 1) }
            knob("plus", value < range.upperBound) { value = min(range.upperBound, value + 1) }
        }
        .padding(.horizontal, 16).padding(.vertical, 10)
        .background(hue.slab, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(hue.seam, lineWidth: 1))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue("\(value) \(unit)")
        .accessibilityAdjustableAction { dir in
            switch dir {
            case .increment: value = min(range.upperBound, value + 1)
            case .decrement: value = max(range.lowerBound, value - 1)
            @unknown default: break
            }
        }
    }

    private func knob(_ g: String, _ on: Bool, _ act: @escaping () -> Void) -> some View {
        Button(action: act) {
            Image(systemName: g).font(.title2.weight(.bold))
                .frame(width: 56, height: 56)
                .foregroundStyle(hue.onTide)
                .background(hue.tide, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
        .disabled(!on)
        .opacity(on ? 1 : 0.35)
        .buttonRepeatBehavior(.enabled)
    }
}
