import Foundation
import Observation
import CoreData

@Observable
final class Atelier {
    let keys = Keyring()
    private let ledger = Ledger.shared

    private(set) var swatches: [Swatch] = []
    private(set) var lines: [Line] = []
    private(set) var hearts: Set<String> = []
    private(set) var harbors: [Harbor] = []
    private(set) var dispatches: [Dispatch] = []

    var portal = false
    private var deferred: (() -> Void)?

    init() {
        SeedRoll.plant(into: ledger)
        swatches = ledger.pull(.swatch, by: [("rank", true)]).map(\.asSwatch)
        keys.onShift = { [weak self] old, new in self?.shift(from: old, to: new) }
        refresh()
        keys.wake()
    }

    private var owner: String? { keys.uid }

    private var mine: NSPredicate {
        if let owner { return NSPredicate(format: "owner == %@", owner) }
        return NSPredicate(format: "owner == nil")
    }

    func refresh() {
        lines = ledger.pull(.line, mine, by: [("added", false)]).map(\.asLine)
        guard owner != nil else {
            hearts = []; harbors = []; dispatches = []
            return
        }
        hearts = Set(ledger.pull(.heart, mine).map { $0.cell("code", "") })
        harbors = ledger.pull(.harbor, mine, by: [("primary", false), ("added", false)]).map(\.asHarbor)
        dispatches = ledger.pull(.dispatch, mine, by: [("added", false)]).map(\.asDispatch)
    }

    private func shift(from old: String?, to new: String?) {
        if old == nil, let new {
            for loose in ledger.pull(.line, NSPredicate(format: "owner == nil")) {
                let twin = ledger.pull(.line, NSPredicate(format: "owner == %@ AND code == %@ AND %K == %@ AND shade == %@", new, loose.cell("code", ""), "size", loose.cell("size", ""), loose.cell("shade", ""))).first
                if let twin {
                    twin.setValue(min(twin.cell("qty", 1) + loose.cell("qty", 1), 20), forKey: "qty")
                    ledger.pad.delete(loose)
                } else {
                    loose.setValue(new, forKey: "owner")
                }
            }
            ledger.seal()
        }
        refresh()
        if new != nil, let next = deferred {
            deferred = nil
            portal = false
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45, execute: next)
        }
    }

    func demand(_ act: @escaping () -> Void) {
        if keys.inside { act(); return }
        deferred = act
        portal = true
    }

    func forgetDemand() { deferred = nil }

    func swatch(_ code: String) -> Swatch? { swatches.first { $0.code == code } }

    var bagCount: Int { lines.reduce(0) { $0 + $1.qty } }

    var bagTotal: Double {
        lines.reduce(0) { sum, l in sum + (swatch(l.code)?.price ?? 0) * Double(l.qty) }
    }

    func stow(_ code: String, size: String, shade: String, qty: Int) {
        let p = NSCompoundPredicate(andPredicateWithSubpredicates: [mine, NSPredicate(format: "code == %@ AND %K == %@ AND shade == %@", code, "size", size, shade)])
        if let hit = ledger.pull(.line, p).first {
            hit.setValue(min(hit.cell("qty", 1) + qty, 20), forKey: "qty")
            hit.setValue(Date(), forKey: "added")
        } else {
            ledger.mint(.line, ["uid": UUID(), "code": code, "size": size, "shade": shade, "qty": Int32(qty), "owner": owner, "added": Date()])
        }
        ledger.seal(); refresh()
    }

    func tune(_ line: Line, _ qty: Int) {
        guard let o = ledger.pull(.line, NSPredicate(format: "uid == %@", line.uid as CVarArg)).first else { return }
        if qty <= 0 { ledger.pad.delete(o) } else { o.setValue(Int32(min(qty, 20)), forKey: "qty") }
        ledger.seal(); refresh()
    }

    func flipHeart(_ code: String) {
        guard let owner else { return }
        let p = NSPredicate(format: "owner == %@ AND code == %@", owner, code)
        if ledger.pull(.heart, p).isEmpty {
            ledger.mint(.heart, ["code": code, "owner": owner, "added": Date()])
        } else {
            ledger.purge(.heart, p)
        }
        ledger.seal(); refresh()
    }

    func keepHarbor(_ h: Harbor) {
        guard let owner else { return }
        let o = ledger.pull(.harbor, NSPredicate(format: "uid == %@", h.uid as CVarArg)).first
            ?? ledger.mint(.harbor, ["uid": h.uid, "owner": owner, "added": Date()])
        let lead = h.primary || harbors.filter { $0.uid != h.uid }.isEmpty
        if lead { ledger.pull(.harbor, mine).forEach { $0.setValue(false, forKey: "primary") } }
        ["name": h.name, "phone": h.phone, "street": h.street, "city": h.city, "zip": h.zip].forEach { o.setValue($0.value, forKey: $0.key) }
        o.setValue(lead, forKey: "primary")
        ledger.seal(); refresh()
    }

    func dropHarbor(_ h: Harbor) {
        ledger.purge(.harbor, NSPredicate(format: "uid == %@", h.uid as CVarArg))
        ledger.seal(); refresh()
        if let first = harbors.first, !harbors.contains(where: \.primary) {
            keepHarbor(Harbor(uid: first.uid, name: first.name, phone: first.phone, street: first.street, city: first.city, zip: first.zip, primary: true))
        }
    }

    func place(name: String, phone: String, address: String, note: String) -> Dispatch? {
        guard let owner, !lines.isEmpty else { return nil }
        let parcels = lines.compactMap { l in
            swatch(l.code).map { Parcel(code: l.code, title: $0.title, size: l.size, shade: l.shade, qty: l.qty, price: $0.price) }
        }
        let bundle = String(data: (try? JSONEncoder().encode(parcels)) ?? Data(), encoding: .utf8) ?? "[]"
        let ref = "WM" + String(Int(Date().timeIntervalSince1970) % 100_000_000) + String(Int.random(in: 10...99))
        let uid = UUID()
        ledger.mint(.dispatch, [
            "uid": uid, "owner": owner, "ref": ref, "added": Date(), "state": Int32(Stage.pending.rawValue),
            "name": name, "phone": phone, "address": address, "note": note, "total": bagTotal, "bundle": bundle
        ])
        ledger.purge(.line, mine)
        ledger.seal(); refresh()
        return dispatches.first { $0.uid == uid }
    }

    func settle(_ d: Dispatch) {
        ledger.pull(.dispatch, NSPredicate(format: "uid == %@", d.uid as CVarArg)).first?.setValue(Int32(Stage.done.rawValue), forKey: "state")
        ledger.seal(); refresh()
    }

    func eraseAccount(pass: String?) async throws {
        guard let gone = owner else { return }
        try await keys.erase(pass: pass)
        let p = NSPredicate(format: "owner == %@", gone)
        ledger.purge(.harbor, p)
        ledger.purge(.heart, p)
        ledger.seal(); refresh()
    }
}
