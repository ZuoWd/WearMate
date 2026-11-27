import SwiftUI

enum Berth: Int, CaseIterable {
    case shop, tools, bag, me

    var title: String {
        switch self {
        case .shop: "Shop"
        case .tools: "Tools"
        case .bag: "Bag"
        case .me: "Me"
        }
    }

    var glyph: String {
        switch self {
        case .shop: "square.grid.2x2.fill"
        case .tools: "wrench.and.screwdriver.fill"
        case .bag: "bag.fill"
        case .me: "person.crop.circle.fill"
        }
    }
}

struct Threshold: View {
    @Environment(Atelier.self) private var atelier
    @Environment(\.hue) private var hue
    @State private var berth: Berth = .shop
    @State private var room: CGFloat = 96
    @State private var sunk: Set<Berth> = []
    @Namespace private var dockNS

    private var hidden: Bool { sunk.contains(berth) }

    var body: some View {
        @Bindable var a = atelier
        ZStack {
            ForEach(Berth.allCases, id: \.self) { b in
                stage(b)
                    .environment(\.dockSink) { down in
                        if down { sunk.insert(b) } else { sunk.remove(b) }
                    }
                    .opacity(berth == b ? 1 : 0)
                    .allowsHitTesting(berth == b)
                    .accessibilityHidden(berth != b)
            }
        }
        .environment(\.dockRoom, room)
        .overlay(alignment: .bottom) {
            dock
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { room = $0 + 8 }
                .ignoresSafeArea(.keyboard, edges: .bottom)
                .offset(y: hidden ? room + 60 : 0)
                .opacity(hidden ? 0 : 1)
                .allowsHitTesting(!hidden)
                .accessibilityHidden(hidden)
                .animation(.snappy(duration: 0.28), value: hidden)
        }
        .background(hue.canvas.ignoresSafeArea())
        .tint(hue.tide)
        .sheet(isPresented: $a.portal, onDismiss: { atelier.forgetDemand() }) {
            Gatehouse()
        }
    }

    @ViewBuilder
    private func stage(_ b: Berth) -> some View {
        switch b {
        case .shop: Gallery()
        case .tools: Toolkit()
        case .bag: Satchel(berth: $berth)
        case .me: Den()
        }
    }

    private var dock: some View {
        HStack(spacing: 6) {
            ForEach(Berth.allCases, id: \.self) { b in
                Button {
                    berth = b
                } label: {
                    VStack(spacing: 4) {
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: b.glyph).font(.system(size: 24, weight: .semibold))
                                .frame(width: 44, height: 30)
                            if b == .bag, atelier.bagCount > 0 {
                                Text("\(atelier.bagCount)")
                                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                                    .foregroundStyle(hue.onChalk)
                                    .padding(.horizontal, 6).frame(minWidth: 22, minHeight: 22)
                                    .background(hue.chalk, in: Capsule())
                                    .overlay(Capsule().strokeBorder(hue.night, lineWidth: 2))
                                    .offset(x: 10, y: -6)
                            }
                        }
                        Text(b.title).font(.loom(.footnote, .bold)).lineLimit(1).minimumScaleFactor(0.7)
                    }
                    .frame(maxWidth: .infinity, minHeight: 62)
                    .foregroundStyle(berth == b ? hue.onChalk : hue.onNight.opacity(0.85))
                    .background {
                        if berth == b {
                            RoundedRectangle(cornerRadius: 14, style: .continuous).fill(hue.chalk)
                                .matchedGeometryEffect(id: "lit", in: dockNS)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(b == .bag && atelier.bagCount > 0 ? "Bag, \(atelier.bagCount) items" : b.title)
                .accessibilityAddTraits(berth == b ? .isSelected : [])
            }
        }
        .padding(8)
        .background(hue.night, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .stitched(20, inset: 4, tint: hue.onNight.opacity(0.2))
        .shadow(color: .black.opacity(0.22), radius: 18, y: 8)
        .padding(.horizontal, 14)
        .padding(.bottom, 4)
        .animation(.snappy(duration: 0.25), value: berth)
        .sensoryFeedback(.selection, trigger: berth)
    }
}
