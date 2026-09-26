import Cadova
import Woodwork

/// The front panel: a thin board closing the opening, set into it rather than
/// laid over it, so its outer face sits flush with the front edges of the two
/// side walls, the bottom board and the lid.
///
/// It floats on a `frontPanelGap` clearance all round, which is what lets it go
/// in and out by hand. Nothing carries it from below at that gap, so the
/// fixings take its weight in shear — see `Docs/Banco/README.md`.
///
/// What it lands on is the divider's front edge, 19 mm wide and the full height
/// of the opening, which is why the divider is pushed back by exactly this
/// panel's thickness. That edge is the natural home for magnets.
struct FrontPanel: Geometry3D {
    let dims: BancoDimensions
    let cutReg: CutRegistry?

    var body: any Geometry3D {
        guard let thickness = dims.frontPanelThickness else { return Box([0.01, 0.01, 0.01]) }
        let gap = dims.frontPanelGap

        return Box([dims.frontPanelWidth, thickness, dims.frontPanelHeight])
            .translated(x: dims.t1 + gap, z: dims.t1 + gap)
            .recordingCut(
                into: cutReg,
                name: "Front panel",
                notes: "Inset, \(fmt(gap)) mm clearance all round; lands on the divider edge"
            )
            .finished(BancoFinishes.divider)
            .inPart(Part("Front panel"))
    }

    private func fmt(_ v: Double) -> String {
        v.rounded() == v ? String(Int(v)) : String(format: "%g", v)
    }
}
