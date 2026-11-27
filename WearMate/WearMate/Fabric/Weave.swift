import SwiftUI
import UIKit

// MARK: - Atelier primitives

struct Stitch: ViewModifier {
    var corner: CGFloat = 14
    var inset: CGFloat = 5
    var tint: Color?
    @Environment(\.hue) private var hue
    func body(content: Content) -> some View {
        content.overlay {
            RoundedRectangle(cornerRadius: max(corner - inset, 2), style: .continuous)
                .strokeBorder(tint ?? hue.seam, style: StrokeStyle(lineWidth: 1.2, dash: [5, 4]))
                .padding(inset)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }
}

extension View {
    func stitched(_ corner: CGFloat = 14, inset: CGFloat = 5, tint: Color? = nil) -> some View {
        modifier(Stitch(corner: corner, inset: inset, tint: tint))
    }
}

private struct ActionBar: ViewModifier {
    @Environment(\.hue) private var hue
    func body(content: Content) -> some View {
        content
            .padding(.horizontal, 18).padding(.top, 12).padding(.bottom, 10)
            .background(hue.canvas.shadow(.drop(color: .black.opacity(0.10), radius: 10, y: -3)))
    }
}

extension View {
    /// Pinned bottom bar for a screen's primary action.
    func actionBar() -> some View { modifier(ActionBar()) }
}

struct Rule: View {
    @Environment(\.hue) private var hue
    var body: some View {
        Rectangle().fill(hue.ink).frame(height: 1.5).accessibilityHidden(true)
    }
}

struct Heading: View {
    let title: String
    var mark: String?
    var trailing: AnyView?
    @Environment(\.hue) private var hue

    init(_ title: String, mark: String? = nil) {
        self.title = title
        self.mark = mark
    }

    init<T: View>(_ title: String, mark: String? = nil, @ViewBuilder trailing: () -> T) {
        self.title = title
        self.mark = mark
        self.trailing = AnyView(trailing())
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                if let mark {
                    Text(mark)
                        .font(.loom(.footnote, .heavy)).monospacedDigit()
                        .foregroundStyle(hue.chalk)
                        .accessibilityHidden(true)
                }
                Text(title)
                    .font(.cut(.title2, .bold))
                    .foregroundStyle(hue.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 0)
                if let trailing { trailing }
            }
            Rule()
        }
    }
}

struct SwatchArt: View {
    let swatch: Swatch
    var corner: CGFloat = 14
    @Environment(\.hue) private var hue

    private var tones: [Color] {
        switch swatch.kind {
        case .magnet: [Color(red: 0.80, green: 0.84, blue: 0.92), Color(red: 0.55, green: 0.63, blue: 0.80)]
        case .oneHand: [Color(red: 0.93, green: 0.87, blue: 0.77), Color(red: 0.80, green: 0.70, blue: 0.55)]
        case .sideOpen: [Color(red: 0.82, green: 0.88, blue: 0.83), Color(red: 0.58, green: 0.72, blue: 0.63)]
        case .aid: [Color(red: 0.91, green: 0.84, blue: 0.86), Color(red: 0.76, green: 0.64, blue: 0.70)]
        case .gear: [Color(red: 0.85, green: 0.83, blue: 0.78), Color(red: 0.60, green: 0.62, blue: 0.58)]
        }
    }

    var body: some View {
        // The gradient sets the size; the photo fills it as an overlay so it can't widen the layout.
        LinearGradient(colors: tones, startPoint: .topLeading, endPoint: .bottomTrailing)
            .overlay {
                if let img = UIImage(named: "sw_\(swatch.code)") {
                    Image(uiImage: img).resizable().scaledToFill()
                } else {
                    Image(systemName: swatch.kind.glyph)
                        .resizable().scaledToFit()
                        .foregroundStyle(.white.opacity(0.92))
                        .padding(36)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
        .accessibilityHidden(true)
    }
}

/// Free shipping / pay-on-delivery promise, styled as a sewn-in garment label.
struct Promise: View {
    @Environment(\.hue) private var hue
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "shippingbox.fill")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(hue.onChalk)
                .frame(width: 44, height: 44)
                .background(hue.chalk, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text("Free shipping · Pay on delivery").font(.loom(.headline, .bold))
                Text("No online payment needed").font(.loom(.subheadline, .medium)).opacity(0.85)
            }
            Spacer(minLength: 0)
        }
        .foregroundStyle(hue.onNight)
        .padding(.horizontal, 16).padding(.vertical, 14)
        .background(hue.night, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .stitched(14, inset: 5, tint: hue.onNight.opacity(0.35))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Free shipping. Pay on delivery. No online payment.")
    }
}

struct Slab: ButtonStyle {
    var quiet = false
    var alarm = false
    @Environment(\.hue) private var hue
    @Environment(\.isEnabled) private var on

    func makeBody(configuration: Configuration) -> some View {
        let fill = alarm ? hue.ember : hue.tide
        let shape = RoundedRectangle(cornerRadius: 14, style: .continuous)
        configuration.label
            .font(.loom(.title3, .bold))
            .frame(maxWidth: .infinity, minHeight: 60)
            .padding(.horizontal, 14)
            .foregroundStyle(quiet ? fill : hue.onTide)
            .background(quiet ? hue.slab : fill, in: shape)
            .overlay { shape.strokeBorder(quiet ? fill : .clear, lineWidth: 2) }
            .stitched(14, inset: 5, tint: quiet ? .clear : hue.onTide.opacity(0.35))
            .background {
                // Pressed-down "lip" gives a tactile, physical button feel.
                shape.fill(Color.black.opacity(quiet ? 0.10 : 0.35))
                    .offset(y: configuration.isPressed ? 0 : 4)
            }
            .offset(y: configuration.isPressed ? 3 : 0)
            .opacity(on ? 1 : 0.4)
            .animation(.snappy(duration: 0.15), value: configuration.isPressed)
            .contentShape(Rectangle())
    }
}

struct Pane<Content: View>: View {
    @Environment(\.hue) private var hue
    var pad: CGFloat = 18
    @ViewBuilder var content: Content
    var body: some View {
        content
            .padding(pad)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(hue.slab, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(hue.seam, lineWidth: 1))
    }
}

struct Tally: View {
    @Binding var value: Int
    var floor = 1
    var ceiling = 20
    var label = "Quantity"
    @Environment(\.hue) private var hue

    var body: some View {
        HStack(spacing: 0) {
            knob("minus", value > floor) { value -= 1 }
            Text("\(value)")
                .font(.cut(.title2, .bold)).monospacedDigit()
                .frame(minWidth: 52)
                .foregroundStyle(hue.ink)
                .contentTransition(.numericText(value: Double(value)))
                .animation(.snappy, value: value)
            knob("plus", value < ceiling) { value += 1 }
        }
        .padding(4)
        .background(hue.slab, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(hue.ink, lineWidth: 1.5))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityValue("\(value)")
        .accessibilityHint("Swipe up or down to change")
        .accessibilityAdjustableAction { d in
            switch d {
            case .increment: if value < ceiling { value += 1 }
            case .decrement: if value > floor { value -= 1 }
            @unknown default: break
            }
        }
    }

    private func knob(_ glyph: String, _ live: Bool, _ act: @escaping () -> Void) -> some View {
        Button(action: act) {
            Image(systemName: glyph)
                .font(.system(size: 20, weight: .heavy))
                .frame(width: 50, height: 50)
                .foregroundStyle(live ? hue.onTide : hue.mute)
                .background(live ? hue.tide : hue.canvas, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
        .disabled(!live)
        .sensoryFeedback(.selection, trigger: value)
    }
}

struct Well: View {
    let title: String
    @Binding var text: String
    var kind: UIKeyboardType = .default
    var secret = false
    var content: UITextContentType?
    var lines = false
    @Environment(\.hue) private var hue
    @FocusState private var focus: Bool
    @State private var peek = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.loom(.subheadline, .bold)).foregroundStyle(focus ? hue.tide : hue.mute)
            HStack {
                Group {
                    if secret && !peek {
                        SecureField("", text: $text)
                    } else if lines {
                        TextField("", text: $text, axis: .vertical).lineLimit(3...6)
                    } else {
                        TextField("", text: $text)
                    }
                }
                .focused($focus)
                .font(.loom(.title3, .medium))
                .foregroundStyle(hue.ink)
                .keyboardType(kind)
                .textContentType(content)
                .textInputAutocapitalization(kind == .emailAddress || secret ? .never : .sentences)
                .autocorrectionDisabled(kind == .emailAddress || secret)
                .accessibilityLabel(title)
                if secret {
                    Button { peek.toggle() } label: {
                        Image(systemName: peek ? "eye.slash.fill" : "eye.fill").font(.title3).frame(width: 44, height: 44)
                    }
                    .foregroundStyle(hue.mute)
                    .accessibilityLabel(peek ? "Hide password" : "Show password")
                }
            }
            .padding(.horizontal, 16).padding(.vertical, 8)
            .frame(minHeight: 60)
            .background(hue.slab, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(focus ? hue.tide : hue.ink.opacity(0.35), lineWidth: focus ? 2.5 : 1.5))
            .animation(.snappy(duration: 0.2), value: focus)
        }
    }
}

struct Chip: View {
    let title: String
    let glyph: String?
    let lit: Bool
    let act: () -> Void
    @Environment(\.hue) private var hue

    var body: some View {
        Button(action: act) {
            HStack(spacing: 8) {
                if let glyph { Image(systemName: glyph) }
                Text(title)
            }
            .font(.loom(.headline, .bold))
            .padding(.horizontal, 18)
            .frame(minHeight: 50)
            .foregroundStyle(lit ? hue.onNight : hue.ink)
            .background(lit ? hue.night : hue.slab, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(lit ? .clear : hue.ink.opacity(0.35), lineWidth: 1.5))
            .overlay(alignment: .topTrailing) {
                if lit {
                    Circle().fill(hue.chalk).frame(width: 10, height: 10).offset(x: 3, y: -3)
                        .accessibilityHidden(true)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(lit ? .isSelected : [])
    }
}

struct Hollow: View {
    let glyph: String
    let title: String
    @Environment(\.hue) private var hue
    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: glyph)
                .font(.system(size: 48, weight: .semibold))
                .foregroundStyle(hue.tide)
                .frame(width: 120, height: 120)
                .background(hue.slab, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
                .stitched(28, inset: 7, tint: hue.tide.opacity(0.5))
            Text(title).font(.cut(.title2, .semibold)).foregroundStyle(hue.ink).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 44)
        .accessibilityElement(children: .combine)
    }
}
