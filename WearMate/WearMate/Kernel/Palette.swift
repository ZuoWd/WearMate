import SwiftUI

struct Hue {
    let canvas: Color
    let slab: Color
    let ink: Color
    let mute: Color
    let tide: Color
    let tideSoft: Color
    let onTide: Color
    let chalk: Color
    let onChalk: Color
    let night: Color
    let onNight: Color
    let ember: Color
    let leaf: Color
    let seam: Color

    static func resolve(_ scheme: ColorScheme, boosted: Bool) -> Hue {
        if scheme == .dark {
            return Hue(
                canvas: Color(red: 0.063, green: 0.075, blue: 0.094),
                slab: Color(red: 0.106, green: 0.122, blue: 0.149),
                ink: Color(red: 0.961, green: 0.945, blue: 0.914),
                mute: boosted ? Color(white: 0.93) : Color(red: 0.78, green: 0.77, blue: 0.75),
                tide: boosted ? Color(red: 0.72, green: 0.82, blue: 1.0) : Color(red: 0.62, green: 0.73, blue: 0.94),
                tideSoft: Color(red: 0.15, green: 0.19, blue: 0.27),
                onTide: Color(red: 0.05, green: 0.08, blue: 0.14),
                chalk: Color(red: 0.95, green: 0.72, blue: 0.36),
                onChalk: Color(red: 0.09, green: 0.10, blue: 0.13),
                night: Color(red: 0.16, green: 0.18, blue: 0.22),
                onNight: Color(red: 0.961, green: 0.945, blue: 0.914),
                ember: Color(red: 1.0, green: 0.56, blue: 0.47),
                leaf: Color(red: 0.52, green: 0.85, blue: 0.64),
                seam: boosted ? Color.white.opacity(0.6) : Color.white.opacity(0.16)
            )
        }
        let ink = Color(red: 0.086, green: 0.102, blue: 0.133)
        return Hue(
            canvas: Color(red: 0.949, green: 0.929, blue: 0.890),
            slab: Color(red: 0.988, green: 0.980, blue: 0.961),
            ink: ink,
            mute: boosted ? Color(red: 0.13, green: 0.15, blue: 0.18) : Color(red: 0.29, green: 0.31, blue: 0.35),
            tide: boosted ? Color(red: 0.08, green: 0.17, blue: 0.36) : Color(red: 0.137, green: 0.251, blue: 0.478),
            tideSoft: Color(red: 0.878, green: 0.898, blue: 0.937),
            onTide: .white,
            chalk: Color(red: 0.914, green: 0.635, blue: 0.231),
            onChalk: ink,
            night: ink,
            onNight: Color(red: 0.961, green: 0.945, blue: 0.914),
            ember: Color(red: 0.66, green: 0.20, blue: 0.12),
            leaf: Color(red: 0.16, green: 0.40, blue: 0.25),
            seam: boosted ? ink : ink.opacity(0.14)
        )
    }
}

private struct HueKey: EnvironmentKey {
    static let defaultValue = Hue.resolve(.light, boosted: false)
}

extension EnvironmentValues {
    var hue: Hue {
        get { self[HueKey.self] }
        set { self[HueKey.self] = newValue }
    }
}

struct HueInjector: ViewModifier {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.colorSchemeContrast) private var contrast
    @AppStorage("wm.boost") private var boost = false
    @AppStorage("wm.grand") private var grand = false

    func body(content: Content) -> some View {
        content
            .environment(\.hue, Hue.resolve(scheme, boosted: boost || contrast == .increased))
            .dynamicTypeSize(grand ? .xxLarge ... .accessibility5 : .large ... .accessibility5)
    }
}

extension Font {
    static func loom(_ style: Font.TextStyle, _ weight: Font.Weight = .regular) -> Font {
        .system(style, design: .default, weight: weight)
    }

    static func cut(_ style: Font.TextStyle, _ weight: Font.Weight = .semibold) -> Font {
        .system(style, design: .serif, weight: weight)
    }
}

extension Double {
    var tag: String { formatted(.currency(code: "USD").locale(Locale(identifier: "en_US"))) }
}
