import SwiftUI

/// Size chart in cm. Each bound is the upper limit (inclusive) for that size.
enum Fit {
    static let ladder = ["S", "M", "L", "XL", "XXL", "3XL", "4XL"]
    private static let chest = [91, 99, 107, 115, 123, 131]
    private static let waist = [75, 83, 91, 99, 107, 115]
    private static let hip = [93, 101, 109, 117, 125, 133]

    private static func rung(_ v: Int, _ bounds: [Int]) -> Int {
        bounds.firstIndex { v <= $0 } ?? bounds.count
    }

    static func top(chest c: Int, roomy: Bool) -> String {
        ladder[min(rung(c, chest) + (roomy ? 1 : 0), ladder.count - 1)]
    }

    static func bottom(waist w: Int, hip h: Int, roomy: Bool) -> String {
        ladder[min(max(rung(w, waist), rung(h, hip)) + (roomy ? 1 : 0), ladder.count - 1)]
    }
}

struct SizeFinder: View {
    @Environment(Atelier.self) private var atelier
    @Environment(\.hue) private var hue
    @AppStorage("wm.fit.chest") private var chest = 96
    @AppStorage("wm.fit.waist") private var waist = 82
    @AppStorage("wm.fit.hip") private var hip = 98
    @AppStorage("wm.fit.inch") private var inch = false
    @AppStorage("wm.fit.roomy") private var roomy = true

    private var top: String { Fit.top(chest: chest, roomy: roomy) }
    private var bottom: String { Fit.bottom(waist: waist, hip: hip, roomy: roomy) }

    private var picks: [Swatch] {
        atelier.swatches.filter { s in
            switch s.kind {
            case .magnet, .oneHand: s.sizes.contains(top)
            case .sideOpen: s.sizes.contains(bottom)
            case .aid, .gear: false
            }
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 10) {
                    Chip(title: "Centimeters", glyph: nil, lit: !inch) { inch = false }
                    Chip(title: "Inches", glyph: nil, lit: inch) { inch = true }
                }
                Dial(title: "Chest", value: shown($chest), range: inch ? 28...63 : 70...160, unit: inch ? "in" : "cm")
                Dial(title: "Waist", value: shown($waist), range: inch ? 22...59 : 55...150, unit: inch ? "in" : "cm")
                Dial(title: "Hips", value: shown($hip), range: inch ? 28...63 : 70...160, unit: inch ? "in" : "cm")
                Toggle(isOn: $roomy) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Extra room for dressing").font(.loom(.headline, .semibold)).foregroundStyle(hue.ink)
                        Text("Go one size up. Easier with stiff joints, braces or a carer helping.")
                            .font(.loom(.subheadline, .medium)).foregroundStyle(hue.mute)
                    }
                }
                .padding(16)
                .background(hue.slab, in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                HStack(spacing: 12) {
                    verdict("Tops", top)
                    verdict("Pants", bottom)
                }
                Text("Measure over light clothing. Between two sizes, pick the larger one.")
                    .font(.loom(.footnote, .medium)).foregroundStyle(hue.mute)

                if !picks.isEmpty {
                    Heading("Available in your size")
                    ForEach(picks) { s in
                        NavigationLink(value: s) { pickRow(s) }.buttonStyle(.plain)
                    }
                }
            }
            .padding(18)
        }
        .background(hue.canvas.ignoresSafeArea())
        .berthed()
        .navigationTitle("Size Finder")
        .toolbar(.visible, for: .navigationBar)
        .animation(.snappy(duration: 0.25), value: top + bottom)
    }

    /// Values are stored in cm; the dial shows inches when chosen.
    private func shown(_ cm: Binding<Int>) -> Binding<Int> {
        guard inch else { return cm }
        return Binding(
            get: { Int((Double(cm.wrappedValue) / 2.54).rounded()) },
            set: { cm.wrappedValue = Int((Double($0) * 2.54).rounded()) }
        )
    }

    private func verdict(_ k: String, _ size: String) -> some View {
        VStack(spacing: 6) {
            Text(k).font(.loom(.caption, .heavy)).textCase(.uppercase).kerning(1).foregroundStyle(hue.onNight.opacity(0.8))
            Text(size).font(.cut(.largeTitle, .bold)).foregroundStyle(hue.chalk)
                .contentTransition(.numericText())
        }
        .frame(maxWidth: .infinity, minHeight: 110)
        .background(hue.night, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .stitched(14, inset: 5, tint: hue.onNight.opacity(0.3))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(k): size \(size)")
    }

    private func pickRow(_ s: Swatch) -> some View {
        HStack(spacing: 14) {
            SwatchArt(swatch: s, corner: 10).frame(width: 64, height: 64)
            VStack(alignment: .leading, spacing: 4) {
                Text(s.title).font(.loom(.headline, .semibold)).foregroundStyle(hue.ink)
                    .multilineTextAlignment(.leading)
                Text("Size \(s.kind == .sideOpen ? bottom : top) · \(s.price.tag)")
                    .font(.loom(.subheadline, .medium)).foregroundStyle(hue.mute)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").font(.headline).foregroundStyle(hue.mute)
        }
        .padding(12)
        .background(hue.slab, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
