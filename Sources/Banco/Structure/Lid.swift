import Cadova
import Woodwork

/// The top: one 560 × 560 board in 19 mm ply, half-lapped into the wall tops.
///
/// The underside is rebated `lapDepth` deep and `lapShoulder` wide along three
/// edges — the two sides and the back — whether or not the back wall is fitted,
/// so it can go in later. The raised outer strips on those wall tops fill the
/// rebates, so the joint reads flush from outside. The front edge is left plain,
/// since the front is open.
///
/// What the lid keeps is the part that matters: from the wall's inner half
/// inwards it is full thickness and dead flat, landing on the three wall tops
/// and on the divider at mid-width, which is housed in a groove rather than
/// butted. **Nothing hangs down into the opening**, so a box slides in from the
/// front and runs the full depth.
///
/// The top is **glued down**, not loose, and there are no fasteners. The lap is
/// there for glue area and for self-alignment during assembly. Glue area across
/// the three walls and the divider comes to about 54,000 mm²; at a conservative
/// 2 MPa that is far more than the joint will ever see, and a glue line is
/// stiffer than any screw, so a screw would carry nothing until the glue failed.
/// Clamp with cauls laid across the top — they reach the divider, which an
/// F-clamp cannot.
///
/// The step down to 13 mm sits in the outermost 4 mm, past the bearing, so the
/// lid is full thickness across essentially the whole support. Bearing on the
/// 15 mm shoulder is about 0.05 MPa.
/// Widest unsupported run is `lidSpan`, about 325 mm, for roughly 0.7 mm of sag
/// under 100 kg, rising to about 1.5 mm at the free front edge.
struct Lid: Geometry3D {
    let dims: BancoDimensions
    let cutReg: CutRegistry?

    var body: any Geometry3D {
        let s = dims.lapShoulder
        let w = dims.outerWidth
        let d = dims.outerDepth

        Box([w, d, dims.t1])
            .translated(z: dims.lidZ)
            .subtracting {
                // Two sides and the back. The front edge stays plain — the
                // front is open, so there is nothing there to lap into.
                for x in [0.0, w - s] {
                    Box([s, d, dims.lapDepth])
                        .translated(x: x, z: dims.lidZ)
                }
                Box([w - 2 * s, s, dims.lapDepth])
                    .translated(x: s, y: d - s, z: dims.lidZ)
                // Groove for the divider's top edge, running out to the open
                // front. Housing it beats butting it: glue in a housing carries
                // compression across a few tenths, where a butt joint leaves air.
                Box([dims.t2, dims.dividerLength, dims.dadoDepth])
                    .translated(x: dims.dividerX, z: dims.lidZ)
            }
            .recordingCut(
                into: cutReg,
                name: "Top",
                notes: "Lapped \(fmt(dims.lapDepth)) × \(fmt(s)) on 3 edges; divider groove"
            )
            .finished(BancoFinishes.birch)
            .inPart(Part("Top"))
    }

    private func fmt(_ v: Double) -> String {
        v.rounded() == v ? String(Int(v)) : String(format: "%g", v)
    }
}
