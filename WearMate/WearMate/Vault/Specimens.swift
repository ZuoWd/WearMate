import Foundation
import CoreData

enum Kind: Int, CaseIterable, Identifiable {
    case magnet, oneHand, sideOpen, aid, gear
    var id: Int { rawValue }

    var title: String {
        switch self {
        case .magnet: "Magnetic Tops"
        case .oneHand: "One-Hand Wear"
        case .sideOpen: "Side-Open Pants"
        case .aid: "Dressing Aids"
        case .gear: "Everyday Gear"
        }
    }

    var glyph: String {
        switch self {
        case .magnet: "tshirt.fill"
        case .oneHand: "hand.point.up.left.fill"
        case .sideOpen: "figure.walk"
        case .aid: "shoeprints.fill"
        case .gear: "figure.roll"
        }
    }
}

enum Need: String, CaseIterable, Identifiable {
    case reach, oneHand, grip, seated, noBend, carer, bed, skin
    var id: String { rawValue }

    var title: String {
        switch self {
        case .reach: "Stiff Shoulders"
        case .oneHand: "One Hand"
        case .grip: "Weak Grip"
        case .seated: "Seated"
        case .noBend: "No Bending"
        case .carer: "Carer Help"
        case .bed: "Bed Rest"
        case .skin: "Sensitive Skin"
        }
    }

    var glyph: String {
        switch self {
        case .reach: "figure.arms.open"
        case .oneHand: "hand.raised.fill"
        case .grip: "hand.draw.fill"
        case .seated: "figure.roll"
        case .noBend: "figure.stand"
        case .carer: "person.2.fill"
        case .bed: "bed.double.fill"
        case .skin: "leaf.fill"
        }
    }
}

enum Assist: Int {
    case solo, either, carer
    var title: String {
        switch self {
        case .solo: "Dress alone"
        case .either: "Alone or assisted"
        case .carer: "Carer friendly"
        }
    }
    var glyph: String {
        switch self {
        case .solo: "person.fill.checkmark"
        case .either: "person.2.circle.fill"
        case .carer: "hands.and.sparkles.fill"
        }
    }
}

struct Swatch: Identifiable, Hashable {
    let code: String
    let title: String
    let kind: Kind
    let price: Double
    let blurb: String
    let traits: [String]
    let sizes: [String]
    let hues: [String]
    let rank: Int
    let needs: [Need]
    let closure: String
    let assist: Assist
    let steps: [String]
    let minutes: Int
    var id: String { code }
}

struct Line: Identifiable, Hashable {
    let uid: UUID
    let code: String
    let size: String
    let shade: String
    let qty: Int
    var id: UUID { uid }
}

struct Harbor: Identifiable, Hashable {
    let uid: UUID
    let name: String
    let phone: String
    let street: String
    let city: String
    let zip: String
    let primary: Bool
    var id: UUID { uid }
    var oneLine: String { [street, city, zip].filter { !$0.isEmpty }.joined(separator: ", ") }
}

struct Parcel: Codable, Hashable {
    let code: String
    let title: String
    let size: String
    let shade: String
    let qty: Int
    let price: Double
}

enum Stage: Int, CaseIterable {
    case pending, shipped, done
    var title: String {
        switch self {
        case .pending: "Awaiting confirmation"
        case .shipped: "Shipped"
        case .done: "Completed"
        }
    }
    var glyph: String {
        switch self {
        case .pending: "clock.fill"
        case .shipped: "shippingbox.fill"
        case .done: "checkmark.seal.fill"
        }
    }
}

struct Dispatch: Identifiable, Hashable {
    let uid: UUID
    let ref: String
    let added: Date
    let stage: Stage
    let name: String
    let phone: String
    let address: String
    let note: String
    let total: Double
    let parcels: [Parcel]
    var id: UUID { uid }
}

extension NSManagedObject {
    var asSwatch: Swatch {
        Swatch(
            code: cell("code", ""),
            title: cell("title", ""),
            kind: Kind(rawValue: cell("kind", 0)) ?? .magnet,
            price: cell("price", 0.0),
            blurb: cell("blurb", ""),
            traits: cell("traits", "").split(separator: "|").map(String.init),
            sizes: cell("sizes", "").split(separator: "|").map(String.init),
            hues: cell("hues", "").split(separator: "|").map(String.init),
            rank: cell("rank", 0),
            needs: cell("needs", "").split(separator: "|").compactMap { Need(rawValue: String($0)) },
            closure: cell("closure", ""),
            assist: Assist(rawValue: cell("assist", 0)) ?? .solo,
            steps: cell("steps", "").split(separator: "|").map(String.init),
            minutes: cell("minutes", 0)
        )
    }

    var asLine: Line {
        Line(uid: cell("uid", UUID()), code: cell("code", ""), size: cell("size", ""), shade: cell("shade", ""), qty: cell("qty", 1))
    }

    var asHarbor: Harbor {
        Harbor(uid: cell("uid", UUID()), name: cell("name", ""), phone: cell("phone", ""), street: cell("street", ""), city: cell("city", ""), zip: cell("zip", ""), primary: cell("primary", false))
    }

    var asDispatch: Dispatch {
        let raw = Data(cell("bundle", "[]").utf8)
        var stage = Stage(rawValue: cell("state", 0)) ?? .pending
        let added: Date = cell("added", Date())
        if stage == .pending, Date().timeIntervalSince(added) > 86_400 { stage = .shipped }
        return Dispatch(
            uid: cell("uid", UUID()),
            ref: cell("ref", ""),
            added: added,
            stage: stage,
            name: cell("name", ""),
            phone: cell("phone", ""),
            address: cell("address", ""),
            note: cell("note", ""),
            total: cell("total", 0.0),
            parcels: (try? JSONDecoder().decode([Parcel].self, from: raw)) ?? []
        )
    }
}
