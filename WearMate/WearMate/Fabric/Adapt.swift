import SwiftUI

extension EnvironmentValues {
    @Entry var dockRoom: CGFloat = 0
    @Entry var dockSink: (Bool) -> Void = { _ in }
}

private struct Berthed: ViewModifier {
    let quay: Bool
    @Environment(\.dockRoom) private var room
    @Environment(\.dockSink) private var sink
    func body(content: Content) -> some View {
        content.safeAreaInset(edge: .bottom, spacing: 0) {
            Color.clear.frame(height: quay ? room : 0).accessibilityHidden(true)
        }
        .onAppear { sink(!quay) }
        .onDisappear { if quay { sink(true) } }
    }
}

extension View {
    func berthed() -> some View { modifier(Berthed(quay: false)) }
    func moored() -> some View { modifier(Berthed(quay: true)) }
}

struct NeedTile: View {
    let need: Need
    let lit: Bool
    let act: () -> Void
    @Environment(\.hue) private var hue

    var body: some View {
        Button(action: act) {
            HStack(spacing: 12) {
                Image(systemName: need.glyph)
                    .font(.system(size: 22, weight: .semibold))
                    .frame(width: 46, height: 46)
                    .foregroundStyle(lit ? hue.onChalk : hue.tide)
                    .background(lit ? hue.chalk : hue.tideSoft, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                Text(need.title)
                    .font(.loom(.headline, .bold))
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                    .foregroundStyle(lit ? hue.onNight : hue.ink)
                Spacer(minLength: 0)
                if lit {
                    Image(systemName: "checkmark").font(.headline.weight(.heavy)).foregroundStyle(hue.chalk)
                }
            }
            .padding(10)
            .frame(maxWidth: .infinity, minHeight: 68, alignment: .leading)
            .background(lit ? hue.night : hue.slab, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(lit ? .clear : hue.seam, lineWidth: 1.5))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(need.title)
        .accessibilityAddTraits(lit ? .isSelected : [])
    }
}

struct NeedDots: View {
    let needs: [Need]
    @Environment(\.hue) private var hue
    var body: some View {
        HStack(spacing: -6) {
            ForEach(needs.prefix(3)) { n in
                Image(systemName: n.glyph)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(hue.tide)
                    .frame(width: 30, height: 30)
                    .background(hue.tideSoft, in: Circle())
                    .overlay(Circle().strokeBorder(hue.slab, lineWidth: 2))
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("For " + needs.map(\.title).joined(separator: ", "))
    }
}

/// Three-cell spec strip, laid out like a garment care label.
struct EaseBand: View {
    let swatch: Swatch
    @Environment(\.hue) private var hue
    var body: some View {
        HStack(spacing: 0) {
            cell("lock.open.fill", "Closure", swatch.closure)
            seam
            cell(swatch.assist.glyph, "Dressing", swatch.assist.title)
            seam
            cell("timer", "Time", "~\(swatch.minutes) min")
        }
        .padding(.vertical, 16)
        .background(hue.night, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .stitched(14, inset: 5, tint: hue.onNight.opacity(0.3))
        .accessibilityElement(children: .combine)
    }

    private var seam: some View {
        Rectangle().fill(hue.onNight.opacity(0.25)).frame(width: 1).padding(.vertical, 4)
    }

    private func cell(_ g: String, _ k: String, _ t: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: g).font(.title3.weight(.bold)).foregroundStyle(hue.chalk)
            Text(k).font(.loom(.caption, .heavy)).textCase(.uppercase).kerning(1).foregroundStyle(hue.onNight.opacity(0.8))
            Text(t).font(.loom(.subheadline, .bold)).foregroundStyle(hue.onNight)
                .multilineTextAlignment(.center).lineLimit(2).minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 6)
    }
}
