import Foundation

struct Bolt {
    let c: String, t: String, k: Kind, p: Double, b: String, f: String, s: String, h: String
    let n: String, z: String, a: Assist, st: String, m: Int
    init(_ c: String, _ t: String, _ k: Kind, _ p: Double, _ b: String, _ f: String, _ s: String, _ h: String, needs n: String, closure z: String, _ a: Assist, steps st: String, min m: Int) {
        self.c = c; self.t = t; self.k = k; self.p = p; self.b = b; self.f = f; self.s = s; self.h = h
        self.n = n; self.z = z; self.a = a; self.st = st; self.m = m
    }
}

enum SeedRoll {
    static let edition = 3

    private static let apparel = "S|M|L|XL|XXL"
    private static let universal = "One Size"

    static let roll: [Bolt] = [
        Bolt("A01", "Magnetic Crew Long Sleeve", .magnet, 34, "Faux buttons outside, magnets inside. Closes itself when edges meet.", "Self-aligning magnets|Raglan sleeves, no overhead lift|Pacemaker-safe magnet strength", apparel, "Mist Blue|Oat|Charcoal", needs: "reach|grip|oneHand", closure: "Magnets", .solo, steps: "Slip one arm in|Swing it over the back|Let the front snap shut", min: 1),
        Bolt("A02", "Magnetic Open Cardigan", .magnet, 46, "Put on from the front like a blanket. Arms stay low.", "Full magnetic front|Extra-wide armholes|Deep pockets for dressing aids", apparel, "Heather Grey|Navy|Sage", needs: "reach|seated|carer", closure: "Magnets", .either, steps: "Drape over the shoulders|Slide arms in|Bring edges together", min: 1),
        Bolt("A03", "Padded Magnetic Light Hoodie", .magnet, 42, "Soft padding where falls and bumps hurt most.", "Elbow and shoulder padding|Magnetic zip line|Hood stays out of the wheels", apparel, "Sky|Stone", needs: "reach|seated|grip", closure: "Magnets", .solo, steps: "Arms in from the front|Guide the magnet line|Pull hood on", min: 1),
        Bolt("A04", "Magnetic Shoulder Tee Plus", .magnet, 26, "Shoulder opens wide for an affected arm. Made after stroke.", "Shoulder magnet opening|Up to 4XL|Tag-free and flat seams", "L|XL|XXL|3XL|4XL", "White|Denim|Moss", needs: "oneHand|reach|skin", closure: "Magnets", .solo, steps: "Open the shoulder|Weaker arm in first|Close over the shoulder", min: 2),
        Bolt("A05", "Back-Magnet High Neck Base Layer", .magnet, 32, "Warm high neck that opens down the back. Nothing over the head.", "Back magnetic seam|Thermal stretch knit|Wide stretch cuffs", apparel, "Black|Cream", needs: "carer|bed|reach", closure: "Magnets", .carer, steps: "Arms into sleeves|Lay against the chest|Carer closes the back", min: 2),
        Bolt("A06", "Magnetic Windproof Vest", .magnet, 49, "Shorter back so it never bunches in a chair.", "Seated-cut short back|Water-resistant shell|One-pull magnetic close", apparel, "Navy|Olive", needs: "seated|grip|reach", closure: "Magnets", .solo, steps: "Arms through wide holes|Bring fronts together|Done", min: 1),
        Bolt("B01", "Side-Open One-Hand Shirt", .oneHand, 38, "Opens along the side seam. One hand does it all.", "Side snap seam|Large loop pull tabs|Wrinkle-free", apparel, "Pale Blue|White", needs: "oneHand|grip", closure: "Snaps", .solo, steps: "Open the side seam|Wrap around the body|Press snaps with one hand", min: 2),
        Bolt("B02", "Open-Shoulder Lounge Set", .oneHand, 58, "Top and pants open flat for easy help with dressing.", "Velcro shoulder seams|Open-side pants|Soft jersey", apparel, "Blue Stripe|Grey Stripe", needs: "carer|bed|oneHand", closure: "Velcro", .carer, steps: "Lay it open flat|Roll the body onto it|Close shoulders and sides", min: 3),
        Bolt("B03", "Wide-Neck Stretch Pullover", .oneHand, 29, "Neck stretches wide enough to pull on with one arm.", "Four-way stretch|Extra-wide neck|Light, tag-free", apparel, "Coral|Teal|Sand", needs: "oneHand|skin", closure: "Stretch", .solo, steps: "Weaker arm in first|Stretch over the head|Other arm in", min: 2),
        Bolt("B04", "Back-Open Bedside Lounge Wear", .oneHand, 54, "Opens at the back. Flat seams protect resting skin.", "Overlap back panel|No seams under the body|Pressure-care fabric", apparel, "Lavender|Ivory", needs: "bed|carer|skin", closure: "Overlap", .carer, steps: "Arms into sleeves|Rest the front in place|Tuck the back panels", min: 2),
        Bolt("C01", "Full Side-Zip Trousers", .sideOpen, 52, "Zips run waist to hem on both sides. Put on while sitting.", "Twin full-length zips|Higher back rise for sitting|No back pockets, less pressure", apparel, "Khaki|Navy|Black", needs: "seated|noBend|carer", closure: "Zips", .either, steps: "Unzip both sides|Lay under the legs|Zip up from the hem", min: 3),
        Bolt("C02", "Side-Snap Thermal Long Johns", .sideOpen, 31, "Warm base layer with side snaps for quick changes.", "Side snap openings|Continence-care friendly|Thermal stretch", apparel, "Grey|Beige", needs: "carer|bed|noBend", closure: "Snaps", .carer, steps: "Open the side snaps|Slide under the body|Snap up both sides", min: 2),
        Bolt("C03", "Magnetic Side-Seam Pants", .sideOpen, 44, "Side seams close with magnets. No small zips to pinch.", "Magnetic side seams|Elastic pull-on waist|Wheelchair-length leg", apparel, "Charcoal|Taupe", needs: "seated|grip|noBend", closure: "Magnets", .either, steps: "Open one side|Slide legs in seated|Press the seam shut", min: 2),
        Bolt("C04", "Summer Side-Open Cropped Pants", .sideOpen, 33, "Cool cropped length that clears leg braces and casts.", "Side Velcro openings|Clears braces and casts|Breathable linen blend", apparel, "Light Blue|Natural", needs: "noBend|seated|carer", closure: "Velcro", .either, steps: "Open the side|Wrap around the leg|Press closed", min: 2),
        Bolt("D01", "No-Tie Elastic Laces", .aid, 9, "Turn any sneaker into a slip-on. Set once, never tie.", "Locking toggle|Fits most shoes|2 pairs", universal, "Black|White|Blue", needs: "oneHand|grip|noBend", closure: "Toggle", .solo, steps: "Thread once|Set the toggle|Slip shoes on forever", min: 1),
        Bolt("D02", "Long Reach Dressing Stick", .aid, 15, "Pull up pants and hook jackets without bending.", "28 in reach|Push and pull hooks|Foam grip", universal, "Blue", needs: "noBend|reach|seated", closure: "Tool", .solo, steps: "Hook the waistband|Pull it up|Push it off to undress", min: 1),
        Bolt("D03", "Button Hook Helper", .aid, 8, "Do small buttons with a big, easy grip.", "Wire loop hook|Chunky soft grip|Zipper pull end", universal, "Blue|Grey", needs: "grip|oneHand", closure: "Tool", .solo, steps: "Loop through the hole|Catch the button|Pull it through", min: 1),
        Bolt("D04", "Sock Aid Slider", .aid, 18, "Socks go on with no bending at the waist.", "Flexible shell|Long pull cords|Fits most socks", universal, "Teal", needs: "noBend|reach|seated", closure: "Tool", .solo, steps: "Slide sock onto the shell|Drop it to the floor|Step in and pull", min: 1),
        Bolt("G01", "Push-Rim Wheelchair Gloves", .gear, 24, "Padded grip for pushing your rims. Protects hands and keeps the chair under control.", "Padded leather palm|Silicone rim grip|Velcro wrist strap|Touchscreen fingertips", "S|M|L|XL", "Black|Grey", needs: "grip|seated|oneHand", closure: "Velcro", .solo, steps: "Slide the weaker hand in|Wrap the wrist strap|Press the Velcro closed", min: 1),
        Bolt("G02", "Wheelchair All-Weather Cape", .gear, 39, "A waterproof cape that covers your lap and the chair, not just your shoulders.", "Waterproof outer|Covers lap and feet|Magnetic shoulder close|Reflective edge trim", universal, "Navy|Forest", needs: "seated|reach|carer", closure: "Magnets", .either, steps: "Drape it over your shoulders|Bring the magnets together|Tuck the lap panel down", min: 1),
        Bolt("G03", "AFO & Brace Extra-Depth Shoes", .gear, 89, "Deep, wide shoes built to go over an AFO or leg brace without forcing.", "Extra-deep toe box|Full Velcro opening|Firm heel support|Removable insole", "6|7|8|9|10|11|12", "Black|Grey", needs: "noBend|grip|carer", closure: "Velcro", .either, steps: "Open the whole upper|Slide the braced foot in|Press the straps closed", min: 2),
        Bolt("G04", "Prosthetic Liner Cover Socks", .gear, 19, "A soft, seam-free cover that sits between liner and socket. Keeps skin dry.", "Seam-free toe|Stretch cuff, no pinch|Cotton over liner|Machine washable", "S|M|L", "White|Beige", needs: "skin|grip|oneHand", closure: "Stretch", .solo, steps: "Roll the sock up|Slide it over the liner|Smooth the cuff", min: 1),
        Bolt("G05", "Ostomy Pouch Cover", .gear, 16, "A quiet cotton cover for an ostomy pouch. Holds it flat under clothing.", "Soft breathable cotton|Flat, quiet profile|Elastic band|Fits most pouches", universal, "Beige|Black", needs: "skin|bed|carer", closure: "Elastic", .solo, steps: "Open the elastic band|Wrap it around the pouch|Tuck the edge flat", min: 1),
        Bolt("G06", "Transfer & Gait Belt", .gear, 29, "Padded handles give a carer a safe hold for transfers and walking.", "Six padded handles|Quick-release buckle|2 in wide webbing|Machine washable", "S|M|L|XL", "Navy|Grey", needs: "carer|grip|noBend", closure: "Buckle", .carer, steps: "Wrap it around the waist|Click the buckle shut|Carer grips the handles", min: 2),
        Bolt("G07", "Weighted Sensory Lap Pad", .gear, 45, "Even, calming weight for the lap. Stays put without a belt or a strap.", "4 lb even weight|Washable cover|Brushed cotton shell|Anchor strap included", universal, "Sage|Sand", needs: "bed|seated|skin", closure: "Strap", .solo, steps: "Settle it on the lap|Smooth the cover|Clip the anchor strap if needed", min: 1),
        Bolt("G08", "Wheelchair Cup & Phone Caddy", .gear, 22, "Clamps to the chair frame. Holds a cup, a bottle and a phone within reach.", "Tool-free clamp|Two cup wells|Phone slot|Fits most frames", universal, "Black|Blue", needs: "oneHand|seated|grip", closure: "Clamp", .solo, steps: "Open the clamp|Clip it to the frame|Drop in a cup and a phone", min: 1)
    ]

    static func plant(into ledger: Ledger) {
        let key = "wm.seed.edition"
        guard UserDefaults.standard.integer(forKey: key) < edition else { return }
        ledger.purge(.swatch, NSPredicate(value: true))
        for (i, r) in roll.enumerated() {
            ledger.mint(.swatch, [
                "code": r.c, "title": r.t, "kind": Int32(r.k.rawValue), "price": r.p,
                "blurb": r.b, "traits": r.f, "sizes": r.s, "hues": r.h, "rank": Int32(i),
                "needs": r.n, "closure": r.z, "assist": Int32(r.a.rawValue), "steps": r.st, "minutes": Int32(r.m)
            ])
        }
        ledger.seal()
        UserDefaults.standard.set(edition, forKey: key)
    }
}
