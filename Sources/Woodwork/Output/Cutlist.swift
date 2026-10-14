import Foundation

/// Creates the directory `path` sits in, if it is not there already. Generators
/// write into folders that may not exist yet — `Build/Shared` has no Cadova
/// `Project` to create it — and `String.write(toFile:)` fails rather than
/// creating one.
func makeParentDirectory(of path: String) throws {
    let dir = (path as NSString).deletingLastPathComponent
    guard !dir.isEmpty else { return }
    try FileManager.default.createDirectory(
        atPath: dir, withIntermediateDirectories: true
    )
}

public struct CutPart: Sendable {
    public let name: String
    public let width: Double      // longest in-plane dimension
    public let depth: Double      // other in-plane dimension
    public let thickness: Double  // plywood thickness
    public let qty: Int
    public let notes: String

    public init(
        name: String,
        width: Double,
        depth: Double,
        thickness: Double,
        qty: Int,
        notes: String = ""
    ) {
        self.name = name
        self.width = width
        self.depth = depth
        self.thickness = thickness
        self.qty = qty
        self.notes = notes
    }
}

/// Writes the cut parts as a markdown list, one line per part:
///
///     - **Top** — 560 × 560 × 19, ×2 — divider groove
///
/// `copies` is how many of the whole item the list covers. Every quantity is
/// multiplied by it, so a banco that nests two to a sheet lists what you
/// actually cut rather than what one box needs.
///
/// `note` goes under the heading. A list that covers a sheet shared between
/// projects, or one that leaves a part off, has to say so on its face.
public func writeCutlist(
    _ parts: [CutPart],
    copies: Int = 1,
    note: String? = nil,
    to path: String = "Cutlist.md"
) throws {
    func fmt(_ d: Double) -> String {
        d.rounded() == d ? String(Int(d)) : String(format: "%g", d)
    }

    var md = "# Cutlist\n\n"
    if copies > 1 {
        md += "Quantities are for \(copies) complete units.\n\n"
    }
    if let note {
        md += "\(note)\n\n"
    }
    for p in parts {
        let dims = "\(fmt(p.width)) × \(fmt(p.depth)) × \(fmt(p.thickness))"
        md += "- **\(p.name)** — \(dims), ×\(p.qty * copies)"
        md += p.notes.isEmpty ? "\n" : " — \(p.notes)\n"
    }

    try makeParentDirectory(of: path)
    try md.write(toFile: path, atomically: true, encoding: .utf8)
}
