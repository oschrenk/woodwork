import Cadova

// Back plate between the side panels, sitting on top of the bottom plate.
// Has a cable-grommet hole in each lower corner. `grommetClearance` is
// the gap between each hole edge and the nearest back-plate edges.
//
// A row of three horizontal cable slots runs across the plate at `slotZ`. The
// outer pair is `outerSlotLength` long and set `slotEdgeMargin` in from the
// plate's edges; the longer `centreSlotLength` one sits on the centreline.
// Each is placed from its own reference, so the wood left between adjacent
// slots falls out of the arithmetic rather than being set directly.
//
// Every slot is a through cut, `slotWidth` wide, with half-round ends — the
// shape a straight bit of that diameter leaves when it travels in a line. The
// opening on the inside face is eased with a `slotRelief` round-over, so it
// measures `slotWidth + 2 * slotRelief` across and its own length plus
// `2 * slotRelief` end to end at that face, and cables bend over a radius
// instead of a sharp arris. The rear face stays flat and square.
struct BackPlate: Geometry3D {
    let width: Double
    let thickness: Double
    let height: Double
    let grommetDiameter: Double
    let grommetClearance: Double
    let slotZ: Double
    let slotWidth: Double
    let slotRelief: Double
    let slotEdgeMargin: Double
    let outerSlotLength: Double
    let centreSlotLength: Double

    init(
        width: Double,
        thickness: Double,
        height: Double,
        grommetDiameter: Double = 50.0,
        grommetClearance: Double = 25.0,
        slotZ: Double,
        slotWidth: Double = 6.0,
        slotRelief: Double = 3.0,
        slotEdgeMargin: Double = 50.0,
        outerSlotLength: Double = 100.0,
        centreSlotLength: Double = 150.0
    ) {
        self.width = width
        self.thickness = thickness
        self.height = height
        self.grommetDiameter = grommetDiameter
        self.grommetClearance = grommetClearance
        self.slotZ = slotZ
        self.slotWidth = slotWidth
        self.slotRelief = slotRelief
        self.slotEdgeMargin = slotEdgeMargin
        self.outerSlotLength = outerSlotLength
        self.centreSlotLength = centreSlotLength
    }

    var body: any Geometry3D {
        let holeZ = grommetClearance + grommetDiameter / 2
        let holeXs = [
            grommetClearance + grommetDiameter / 2,          // lower-left
            width - grommetClearance - grommetDiameter / 2,  // lower-right
        ]

        let slotRadius = slotWidth / 2
        // `slotEdgeMargin` is clear wood between the plate's edge and the
        // nearest slot end, so an outer slot's centre sits half its own length
        // further in again.
        let slots: [(x: Double, length: Double)] = [
            (slotEdgeMargin + outerSlotLength / 2, outerSlotLength),
            (width / 2, centreSlotLength),
            (width - slotEdgeMargin - outerSlotLength / 2, outerSlotLength),
        ]

        // The slots' edge loops on the inside face (y = 0). The z band holds
        // nothing but this row — the grommet holes sit far below it, and the
        // plate's own outline edges all run outside it — so bounding y and z
        // is enough to pick out exactly this row's loops.
        let openingEdges = EdgeQuery
            .within(.y, ...0.01)
            .within(.z, (slotZ - slotWidth) ... (slotZ + slotWidth))

        return Box([width, thickness, height])
            .subtracting {
                for holeX in holeXs {
                    Cylinder(diameter: grommetDiameter, height: thickness + 2)
                        .rotated(x: -90°)
                        .translated(x: holeX, y: -1, z: holeZ)
                }

                for slot in slots {
                    // Distance the bit's centre travels — the overall length
                    // less one diameter, since a half-round end sits beyond
                    // each end of the travel.
                    let travel = slot.length - slotWidth
                    Union {
                        Rectangle([travel, slotWidth]).aligned(at: .center)
                        Circle(radius: slotRadius).translated(x: -travel / 2)
                        Circle(radius: slotRadius).translated(x: travel / 2)
                    }
                    .extruded(height: thickness + 2)
                    .rotated(x: -90°)
                    .translated(x: slot.x, y: -1, z: slotZ)
                }
            }
            .shapingEdges(.fillet(radius: slotRelief), matching: openingEdges)
    }
}
