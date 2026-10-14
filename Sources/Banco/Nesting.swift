import Woodwork

/// Cut pieces for the sheet-nesting layout, grouped by plywood thickness.
///
/// Sizes come from `BancoDimensions`, so they track the model rather than being
/// retyped. Parts of the same thickness share a sheet; different thicknesses
/// cannot, so each group is packed on its own. With the default dimensions the
/// divider is the same 19 mm as the carcass, and two complete boxes land on one
/// sheet — see `boxes` in `main.swift`.
///
/// The packer is free to rotate a piece and marks it with ⟳ when it does — check
/// that against the grain direction before cutting. Grain wants to run the long
/// way on the walls and the divider. On the top it barely matters: it is carried
/// on three lines 325 mm apart one way and continuously the other, so neither
/// axis takes a long span.
enum BancoNesting {
    /// Every part, with the thickness it is cut from. `copies` repeats the whole
    /// list, so two boxes nest together on one sheet instead of one box per sheet.
    static func parts(_ d: BancoDimensions, copies: Int = 1)
        -> [(thickness: Double, piece: SheetPiece)]
    {
        func p(_ name: String, _ t: Double, _ w: Double, _ h: Double)
            -> (thickness: Double, piece: SheetPiece)
        {
            (t, SheetPiece(name: name, group: "\(fmt(t)) mm film ply", width: w, height: h))
        }
        var parts = [
            p("Top", d.t1, d.outerWidth, d.outerDepth),
            p("Bottom", d.t1, d.outerWidth, d.outerDepth),
            p("Side wall L", d.t1, d.outerDepth, d.wallBoardHeight),
            p("Side wall R", d.t1, d.outerDepth, d.wallBoardHeight),
            p("Divider", d.t2, d.dividerBoardLength, d.dividerHeight),
        ]
        if d.backWall {
            parts.append(p("Back wall", d.t1, d.crossPieceLength, d.wallBoardHeight))
        }
        if let front = d.frontPanelThickness {
            parts.append(p("Front panel", front, d.frontPanelWidth, d.frontPanelHeight))
        }
        return Array(repeating: parts, count: copies).flatMap { $0 }
    }

    /// The parts grouped into one packing job per thickness, thickest first.
    static func byThickness(_ d: BancoDimensions, copies: Int = 1)
        -> [(thickness: Double, pieces: [SheetPiece])]
    {
        Dictionary(grouping: parts(d, copies: copies), by: \.thickness)
            .map { (thickness: $0.key, pieces: $0.value.map(\.piece)) }
            .sorted { $0.thickness > $1.thickness }
    }

    static func fmt(_ v: Double) -> String {
        v.rounded() == v ? String(Int(v)) : String(format: "%g", v)
    }
}
