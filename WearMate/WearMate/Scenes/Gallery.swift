import SwiftUI
import UIKit

struct Gallery: View {
    @Environment(Atelier.self) private var atelier
    @Environment(\.hue) private var hue
    @Environment(\.dynamicTypeSize) private var type
    @State private var kind: Kind?
    @State private var need: Need?
    @State private var query = ""

    private var shown: [Swatch] {
        atelier.swatches.filter { s in
            (kind == nil || s.kind == kind) &&
            (need.map { s.needs.contains($0) } ?? true) &&
            (query.isEmpty || s.title.localizedCaseInsensitiveContains(query) || s.blurb.localizedCaseInsensitiveContains(query))
        }
    }

    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 16, alignment: .top), count: type.isAccessibilitySize ? 1 : 2)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 26) {
                    crest
                    Promise()
                    seeker
                    needGrid
                    VStack(alignment: .leading, spacing: 14) {
                        Heading("The collection", mark: "02") {
                            Text("\(shown.count) items").font(.loom(.subheadline, .bold)).foregroundStyle(hue.mute)
                        }
                        shelfRow
                        LazyVGrid(columns: columns, spacing: 18) {
                            ForEach(shown) { s in
                                NavigationLink(value: s) { Tile(swatch: s) }
                                    .buttonStyle(.plain)
                            }
                        }
                        if shown.isEmpty { Hollow(glyph: "magnifyingglass", title: "Nothing found") }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.immediately)
            .moored()
            .background(hue.canvas.ignoresSafeArea())
            .navigationDestination(for: Swatch.self) { SwatchSheet(swatch: $0) }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var crest: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                Text("WearMate").font(.cut(.title3, .bold)).foregroundStyle(hue.ink)
                Spacer()
                Text("Adaptive Atelier").font(.loom(.caption, .heavy)).textCase(.uppercase).kerning(1.6)
                    .foregroundStyle(hue.mute)
            }
            Rule()
            ZStack(alignment: .bottomLeading) {
                Color.clear
                    .frame(maxWidth: .infinity)
                    .frame(height: 230)
                    .overlay {
                        if let img = UIImage(named: "hero") {
                            Image(uiImage: img).resizable().scaledToFill()
                        } else {
                            LinearGradient(colors: [hue.tide, hue.night], startPoint: .topLeading, endPoint: .bottomTrailing)
                        }
                    }
                    .clipped()
                LinearGradient(colors: [.clear, .black.opacity(0.7)], startPoint: .center, endPoint: .bottom)
                VStack(alignment: .leading, spacing: 6) {
                    Text("Clothes that\nopen your way").font(.cut(.largeTitle, .bold))
                        .fixedSize(horizontal: false, vertical: true)
                    Text("Magnets, side zips and one-hand designs").font(.loom(.subheadline, .semibold)).opacity(0.92)
                }
                .foregroundStyle(.white)
                .padding(20)
            }
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .stitched(16, inset: 7, tint: .white.opacity(0.45))
        }
        .padding(.top, 8)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private var seeker: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass").font(.title3.weight(.bold)).foregroundStyle(hue.ink)
            TextField("", text: $query, prompt: Text("Search clothing and aids").foregroundStyle(hue.mute))
                .font(.loom(.title3, .medium))
                .submitLabel(.search)
                .autocorrectionDisabled()
            if !query.isEmpty {
                Button { query = "" } label: {
                    Image(systemName: "xmark.circle.fill").font(.title2).frame(width: 44, height: 44)
                }
                .foregroundStyle(hue.mute)
                .accessibilityLabel("Clear search")
            }
        }
        .padding(.horizontal, 16)
        .frame(minHeight: 60)
        .background(hue.slab, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(hue.ink, lineWidth: 1.5))
    }

    private var needGrid: some View {
        VStack(alignment: .leading, spacing: 14) {
            Heading("Shop by need", mark: "01") {
                if need != nil {
                    Button("Clear") { need = nil }
                        .font(.loom(.headline, .bold))
                        .foregroundStyle(hue.tide)
                        .frame(minWidth: 44, minHeight: 44)
                }
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: type.isAccessibilitySize ? 1 : 2), spacing: 10) {
                ForEach(Need.allCases) { n in
                    NeedTile(need: n, lit: need == n) { need = need == n ? nil : n }
                }
            }
        }
        .animation(.snappy, value: need)
        .sensoryFeedback(.selection, trigger: need)
    }

    private var shelfRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                Chip(title: "All", glyph: nil, lit: kind == nil) { kind = nil }
                ForEach(Kind.allCases) { k in
                    Chip(title: k.title, glyph: k.glyph, lit: kind == k) { kind = k }
                }
            }
            .padding(.vertical, 4)
        }
        .scrollClipDisabled()
        .animation(.snappy, value: kind)
    }
}

struct Tile: View {
    let swatch: Swatch
    @Environment(Atelier.self) private var atelier
    @Environment(\.hue) private var hue

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SwatchArt(swatch: swatch, corner: 0)
                .aspectRatio(0.9, contentMode: .fit)
                .overlay(alignment: .topTrailing) { HeartKnob(code: swatch.code).padding(8) }
                .overlay(alignment: .bottomLeading) {
                    Text(swatch.price.tag)
                        .font(.cut(.headline, .bold))
                        .foregroundStyle(hue.onChalk)
                        .padding(.horizontal, 10).padding(.vertical, 6)
                        .background(hue.chalk, in: UnevenRoundedRectangle(topTrailingRadius: 10, style: .continuous))
                        .lineLimit(1).fixedSize()
                }
            VStack(alignment: .leading, spacing: 10) {
                Text(swatch.title)
                    .font(.cut(.headline, .semibold))
                    .foregroundStyle(hue.ink)
                    .lineLimit(3)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Rectangle().fill(hue.seam).frame(height: 1)
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 6) {
                        closure
                        Spacer(minLength: 4)
                        NeedDots(needs: swatch.needs)
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        closure
                        NeedDots(needs: swatch.needs)
                    }
                }
            }
            .padding(12)
        }
        .background(hue.slab)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(hue.seam, lineWidth: 1))
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(swatch.title), \(swatch.closure), \(swatch.price.tag), for \(swatch.needs.map(\.title).joined(separator: ", "))")
        .accessibilityHint("Opens details")
    }

    private var closure: some View {
        HStack(spacing: 5) {
            Image(systemName: "lock.open.fill").font(.caption.weight(.bold))
            Text(swatch.closure).font(.loom(.footnote, .bold)).lineLimit(2)
        }
        .foregroundStyle(hue.leaf)
    }
}

struct HeartKnob: View {
    let code: String
    @Environment(Atelier.self) private var atelier
    @Environment(\.hue) private var hue

    var body: some View {
        let on = atelier.hearts.contains(code)
        Button {
            atelier.demand { atelier.flipHeart(code) }
        } label: {
            Image(systemName: on ? "heart.fill" : "heart")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(on ? hue.ember : hue.ink)
                .frame(width: 48, height: 48)
                .background(hue.slab, in: Circle())
                .overlay(Circle().strokeBorder(hue.seam, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.impact(weight: .light), trigger: on)
        .accessibilityLabel(on ? "Remove from saved" : "Save")
    }
}
