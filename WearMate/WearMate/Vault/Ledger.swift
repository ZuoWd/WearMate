import CoreData

enum Column {
    case text(String, optional: Bool = false)
    case whole(String)
    case real(String)
    case flag(String)
    case stamp(String)
    case token(String)

    var attribute: NSAttributeDescription {
        let a = NSAttributeDescription()
        switch self {
        case let .text(n, o): a.name = n; a.attributeType = .stringAttributeType; a.isOptional = o; if !o { a.defaultValue = "" }
        case let .whole(n): a.name = n; a.attributeType = .integer32AttributeType; a.defaultValue = 0; a.isOptional = false
        case let .real(n): a.name = n; a.attributeType = .doubleAttributeType; a.defaultValue = 0.0; a.isOptional = false
        case let .flag(n): a.name = n; a.attributeType = .booleanAttributeType; a.defaultValue = false; a.isOptional = false
        case let .stamp(n): a.name = n; a.attributeType = .dateAttributeType; a.isOptional = true
        case let .token(n): a.name = n; a.attributeType = .UUIDAttributeType; a.isOptional = true
        }
        return a
    }
}

enum Shelf: String, CaseIterable {
    case swatch = "WMSwatch"
    case line = "WMLine"
    case heart = "WMHeart"
    case harbor = "WMHarbor"
    case dispatch = "WMDispatch"

    var columns: [Column] {
        switch self {
        case .swatch:
            [.text("code"), .text("title"), .whole("kind"), .real("price"), .text("blurb"), .text("traits"), .text("sizes"), .text("hues"), .whole("rank"), .text("needs"), .text("closure"), .whole("assist"), .text("steps"), .whole("minutes")]
        case .line:
            [.token("uid"), .text("code"), .text("size"), .text("shade"), .whole("qty"), .text("owner", optional: true), .stamp("added")]
        case .heart:
            [.text("code"), .text("owner"), .stamp("added")]
        case .harbor:
            [.token("uid"), .text("owner"), .text("name"), .text("phone"), .text("street"), .text("city"), .text("zip"), .flag("primary"), .stamp("added")]
        case .dispatch:
            [.token("uid"), .text("owner"), .text("ref"), .stamp("added"), .whole("state"), .text("name"), .text("phone"), .text("address"), .text("note"), .real("total"), .text("bundle")]
        }
    }
}

final class Ledger {
    static let shared = Ledger()
    let vessel: NSPersistentContainer

    private init() {
        let model = NSManagedObjectModel()
        model.entities = Shelf.allCases.map { shelf in
            let e = NSEntityDescription()
            e.name = shelf.rawValue
            e.managedObjectClassName = NSStringFromClass(NSManagedObject.self)
            e.properties = shelf.columns.map(\.attribute)
            return e
        }
        vessel = NSPersistentContainer(name: "WearMateLedger", managedObjectModel: model)
        let d = vessel.persistentStoreDescriptions.first
        d?.shouldMigrateStoreAutomatically = true
        d?.shouldInferMappingModelAutomatically = true
        vessel.loadPersistentStores { _, _ in }
        vessel.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }

    var pad: NSManagedObjectContext { vessel.viewContext }

    func pull(_ shelf: Shelf, _ where: NSPredicate? = nil, by keys: [(String, Bool)] = []) -> [NSManagedObject] {
        let r = NSFetchRequest<NSManagedObject>(entityName: shelf.rawValue)
        r.predicate = `where`
        r.sortDescriptors = keys.map { NSSortDescriptor(key: $0.0, ascending: $0.1) }
        return (try? pad.fetch(r)) ?? []
    }

    @discardableResult
    func mint(_ shelf: Shelf, _ values: [String: Any?]) -> NSManagedObject {
        let o = NSEntityDescription.insertNewObject(forEntityName: shelf.rawValue, into: pad)
        values.forEach { o.setValue($0.value, forKey: $0.key) }
        return o
    }

    func purge(_ shelf: Shelf, _ where: NSPredicate) {
        pull(shelf, `where`).forEach(pad.delete)
    }

    func seal() {
        guard pad.hasChanges else { return }
        try? pad.save()
    }
}

extension NSManagedObject {
    func cell<T>(_ key: String, _ fallback: T) -> T {
        (value(forKey: key) as? T) ?? fallback
    }
}
