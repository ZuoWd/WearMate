import SwiftUI

struct SwatchSheet: View {
    let swatch: Swatch
    @Environment(Atelier.self) private var atelier
    @Environment(\.hue) private var hue
    @Environment(\.dismiss) private var dismiss
    @State private var size = ""
    @State private var shade = ""
    @State private var qty = 1
    @State private var flash = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                SwatchArt(swatch: swatch, corner: 18)
                    .aspectRatio(1, contentMode: .fit)
                    .stitched(18, inset: 8, tint: .white.opacity(0.5))
                    .overlay(alignment: .topTrailing) { HeartKnob(code: swatch.code).padding(14) }

                VStack(alignment: .leading, spacing: 10) {
                    Label(swatch.kind.title, systemImage: swatch.kind.glyph)
                        .font(.loom(.footnote, .heavy)).textCase(.uppercase).kerning(1.2)
                        .foregroundStyle(hue.tide)
                    Text(swatch.title).font(.cut(.largeTitle, .bold)).foregroundStyle(hue.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    HStack(alignment: .center, spacing: 12) {
                        Text(swatch.price.tag).font(.cut(.title, .bold)).foregroundStyle(hue.onChalk)
                            .padding(.horizontal, 14).padding(.vertical, 6)
                            .background(hue.chalk, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        Text("Free shipping").font(.loom(.subheadline, .bold)).foregroundStyle(hue.leaf)
                    }
                    Rule().padding(.vertical, 4)
                    Text(swatch.blurb).font(.loom(.body, .medium)).foregroundStyle(hue.mute)
                        .lineSpacing(3)
                        .fixedSize(horizontal: false, vertical: true)
                }

                EaseBand(swatch: swatch)

                madeFor

                steps

                Promise()

                Pane {
                    VStack(alignment: .leading, spacing: 14) {
                        ForEach(swatch.traits, id: \.self) { t in
                            Label {
                                Text(t).font(.loom(.body, .medium)).foregroundStyle(hue.ink)
                            } icon: {
                                Image(systemName: "checkmark.circle.fill").foregroundStyle(hue.leaf).font(.title3)
                            }
                        }
                    }
                }

                picker("Size", swatch.sizes, $size)
                picker("Color", swatch.hues, $shade)

                HStack {
                    Text("Quantity").font(.cut(.title3, .bold)).foregroundStyle(hue.ink)
                    Spacer()
                    Tally(value: $qty)
                }
            }
            .padding(18)
            .padding(.bottom, 12)
        }
        .background(hue.canvas.ignoresSafeArea())
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .safeAreaInset(edge: .bottom) {
            Button {
                atelier.stow(swatch.code, size: size, shade: shade, qty: qty)
                flash = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) { flash = false }
            } label: {
                Label(flash ? "Added" : "Add to Bag · \((swatch.price * Double(qty)).tag)", systemImage: flash ? "checkmark" : "bag.badge.plus")
                    .contentTransition(.symbolEffect(.replace))
            }
            .buttonStyle(Slab())
            .actionBar()
            .sensoryFeedback(.success, trigger: flash) { _, n in n }
            .accessibilityHint("\(size), \(shade), quantity \(qty)")
        }
        .berthed()
        .animation(.snappy, value: flash)
        .onAppear {
            if size.isEmpty { size = swatch.sizes.first ?? "" }
            if shade.isEmpty { shade = swatch.hues.first ?? "" }
        }
    }

    private var madeFor: some View {
        VStack(alignment: .leading, spacing: 12) {
            Heading("Made for")
            FlowRow(spacing: 10) {
                ForEach(swatch.needs) { n in
                    Label(n.title, systemImage: n.glyph)
                        .font(.loom(.subheadline, .bold))
                        .foregroundStyle(hue.tide)
                        .padding(.horizontal, 14)
                        .frame(minHeight: 44)
                        .background(hue.tideSoft, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
            }
        }
    }

    private var steps: some View {
        Pane {
            VStack(alignment: .leading, spacing: 14) {
                Heading("How it goes on")
                ForEach(Array(swatch.steps.enumerated()), id: \.offset) { i, t in
                    HStack(alignment: .top, spacing: 14) {
                        Text(String(format: "%02d", i + 1))
                            .font(.cut(.title3, .bold)).monospacedDigit()
                            .foregroundStyle(hue.chalk)
                            .frame(width: 40, alignment: .leading)
                        Text(t).font(.loom(.body, .medium)).foregroundStyle(hue.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("Step \(i + 1), \(t)")
                }
            }
        }
    }

    private func picker(_ title: String, _ options: [String], _ pick: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Heading(title)
            FlowRow(spacing: 10) {
                ForEach(options, id: \.self) { o in
                    Chip(title: o, glyph: pick.wrappedValue == o ? "checkmark" : nil, lit: pick.wrappedValue == o) { pick.wrappedValue = o }
                        .accessibilityLabel("\(title) \(o)")
                }
            }
        }
    }
}

struct FlowRow: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, rowH: CGFloat = 0, widest: CGFloat = 0
        for v in subviews {
            let s = v.sizeThatFits(.unspecified)
            let w = min(s.width, width)
            if x > 0, x + w > width { x = 0; y += rowH + spacing; rowH = 0 }
            x += w + spacing
            rowH = max(rowH, s.height)
            widest = max(widest, x - spacing)
        }
        return CGSize(width: width.isFinite ? width : widest, height: y + rowH)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, rowH: CGFloat = 0
        for v in subviews {
            let s = v.sizeThatFits(.unspecified)
            let w = min(s.width, bounds.width)
            if x > bounds.minX, x + w > bounds.maxX { x = bounds.minX; y += rowH + spacing; rowH = 0 }
            v.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(width: w, height: s.height))
            x += w + spacing
            rowH = max(rowH, s.height)
        }
    }
}
