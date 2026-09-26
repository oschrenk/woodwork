import Cadova

/// A braked 3.5 inch plate caster, to the spec in `Docs/Banco/README.md`.
///
/// Modelled with its plate's TOP face flush at z = 0 and centred on the swivel
/// axis, so it sits against the underside of the bottom board and everything
/// hangs below. Overall height is `totalHeight`, which sets the seat height.
///
/// Dimensions are a representative 3.5 inch braked furniture caster rather than one
/// specific part. Check the plate and bolt pattern against whatever you buy —
/// `BancoDimensions.casterPlateSize` and `casterBoltPitch` drive the holes in
/// the bottom board, so changing them there moves the holes.
struct SeatCaster: Geometry3D {
    let plateSize: Double
    let boltPitch: Double
    let boltDiameter: Double
    let totalHeight: Double

    let wheelDiameter = 88.9 // 3.5 inch
    let wheelWidth = 28.0
    let plateThickness = 4.0
    let swivelDiameter = 42.0
    let swivelHeight = 12.0
    let trail = 12.0
    let forkLegThickness = 4.0
    let forkGap = 2.0

    var body: any Geometry3D {
        let wheelR = wheelDiameter / 2
        let wheelZ = -(totalHeight - wheelR)
        let housingTop = -plateThickness
        let housingBottom = housingTop - swivelHeight
        let legInner = wheelWidth / 2 + forkGap
        let legOuter = legInner + forkLegThickness
        let legLength = 26.0

        let plate = Rectangle([plateSize, plateSize])
            .rounded(radius: 6)
            .extruded(height: plateThickness)
            .subtracting {
                for x in [-boltPitch / 2, boltPitch / 2] {
                    for y in [-boltPitch / 2, boltPitch / 2] {
                        Cylinder(diameter: boltDiameter + 1, height: plateThickness + 2)
                            .translated(x: x, y: y, z: -1)
                    }
                }
            }
            .translated(z: -plateThickness)

        let mechanism = Union {
            Cylinder(diameter: swivelDiameter, height: swivelHeight)
                .translated(z: housingBottom)

            Box([legLength + trail, 2 * legOuter, swivelHeight])
                .translated(x: -legLength / 2, y: -legOuter, z: housingBottom)

            for sy in [legInner, -legOuter] {
                Box([legLength, forkLegThickness, housingBottom - wheelZ])
                    .translated(x: trail - legLength / 2, y: sy, z: wheelZ)
            }

            Cylinder(diameter: wheelDiameter, height: wheelWidth)
                .rotated(x: 90°)
                .translated(x: trail, y: wheelWidth / 2, z: wheelZ)

            // Brake pedal — a tab projecting behind the wheel, pressed to lock.
            Box([22, 2 * legOuter, 4])
                .translated(x: trail - 34, y: -legOuter, z: wheelZ - wheelR + 10)
        }

        return Union {
            plate
            mechanism.rotated(z: 90°)
        }
    }
}

/// Casters at the given swivel-axis mount points.
func seatCasters(_ points: [(x: Double, y: Double)], dims: BancoDimensions) -> any Geometry3D {
    Union {
        for p in points {
            SeatCaster(
                plateSize: dims.casterPlateSize,
                boltPitch: dims.casterBoltPitch,
                boltDiameter: dims.casterBoltDiameter,
                totalHeight: dims.casterHeight
            )
            .translated(x: p.x, y: p.y)
        }
    }
}
