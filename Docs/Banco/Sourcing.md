# Sourcing

What to settle before buying the plywood, and what to ask at the counter.

**Supplier:** CMA Maderas (Comercial El Ángel). Main branch 8 Avenida 5-99,
Zona 19, Colonia La Florida, Guatemala. Other branches under
[Ubicaciones](https://comercialelangel.com.gt/pages/ubicaciones).
Tel +502 2444-1200, WhatsApp +502 5479 3483,
servicioalcliente@comercialelangel.com.gt

**Board:** [Plywood Fenólico Film
Amarillo](https://comercialelangel.com.gt/products/plywood-fenolico-film-amarillo),
3/4", 1.22 × 2.44 m. Quote only — the site lists no price and publishes no data
sheet.

It is concrete formwork board, not furniture board. Everything below follows
from that.

## Take with you

- `Cutlist.md` and the sheet layout, `Build/Banco/Nesting-19mm-1.svg`
- A digital caliper. The thickness on the label is nominal
- A torch, for looking into the core along a cut edge
- A tape, to check the sheet really is 1220 × 2440
- CorteCloud (cortecloud.com/gt) is CMA's free cut optimiser and returns an
  automatic quote. Have the part list ready to type in

## What to look out for

- Ask to see a **cut edge from the batch you would actually buy**, not a
  showroom sample
- Shine the torch along the core. Look for voids and for overlapped veneers.
  **This is the one thing that can fail this design** — every joint is a housing
  or a lap cut into an edge, so a void sits exactly where the load goes
- Count the plies. More plies at the same thickness is the more stable board
- Caliper the thickness at the four corners and the middle. Write down the
  **smallest** reading. The joinery is cut to the real thickness, not the label
- Stand the sheet on edge and sight down the face. Formwork board gets stacked
  badly and takes a bow
- Check the film for scuffs, and the edges for delamination
- Check whether the edges are sealed, and in what colour. That seal shows on
  every edge you do not cut
- Smell it. Phenolic boards can smell for weeks, and this one lives indoors

## Material

- ¿Cuál es el espesor real en milímetros? — expect 17.5 or 18, not 19
- ¿Cuántas chapas tiene?
- ¿Qué madera es el núcleo? — eucalipto, álamo, pino, abedul o combi
- ¿El núcleo es libre de vacíos y traslapes?
- ¿Qué pegamento usa? ¿Es fenólico WBP, EN 314-2 clase 3?
- ¿Cuánto pesa una hoja? — the quickest proxy for core density. A 4 × 8 at 18 mm
  runs about 22 kg on a birch core and about 27 kg on eucalyptus
- ¿Tienen la ficha técnica del fabricante?
- ¿De qué origen es la hoja?
- ¿Cuál es el precio por hoja, con IVA?
- ¿Cuántas hojas del mismo lote tienen? — one batch means one thickness across
  both boxes

## One face or two

- ¿El film viene en una cara o en ambas caras?
- ¿Cuál es el gramaje del film, en g/m², por cara? — 120, 220 or 440, quoted as
  face/back. "220/220" is both sides equal, "220/120" is a working face and a
  lighter back
- Then turn a sheet over in the rack and look. The answer is visible

It decides two things:

- **The divider.** It shows a face into each bay, so a one-sided board leaves
  one bay looking at bare core
- **The glue.** PVA does not bond to phenolic film. Most glue lines here land on
  machined surfaces that expose bare core, but two do not: the divider's faces in
  their grooves, and the back wall's faces in the side-wall rebates. Sand the
  film off those strips before glue

## How we cut it

CMA already advertise, on their
[Servicios](https://comercialelangel.com.gt/pages/servicios) page:

- Despiece y modulado — cut optimisation
- Corte — computerised vertical and horizontal beam saws, Leuco blades
- Pegado de canto — automated edge banding, profiled and corner-rounded
- Perforaciones — CNC drilling for hinges, dowels, handles and minifix, plus
  **grabados CNC** and **ranuras para armado**
- CorteCloud — free cut optimiser with an automatic quote

What to ask:

- ¿Me pueden cortar la hoja a medida? ¿Cuál es la tolerancia, en milímetros? —
  ask for ±0.5 mm or better
- ¿Cuál es el ancho del disco (kerf)? — the nesting assumes 3 mm, and a different
  kerf changes the layout
- ¿Pueden hacer ranuras de 19 mm de ancho por 6 mm de profundidad? — the divider
  grooves in the bottom board and in the top's underside
- ¿Pueden hacer rebajes en el canto? — the side walls take a 9.5 mm rebate at the
  back, and the top and the wall tops take a 3 × 9.5 half-lap
- ¿Tienen router CNC, no solo seccionadora? ¿Aceptan un archivo DXF o SVG? — the
  whole box is one CNC setup
- ¿Pueden taladrar y avellanar los 16 agujeros M6 del fondo?
- ¿Cuánto cobran por corte y cuánto por hoja? ¿Cuánto tardan?

If they will only cut to size, that is still fine. You come home with twelve
rectangles and rout every housing yourself with a straight bit and a guide.

## When you have the thickness

- Set `t1` and `t2` in `Sources/Banco/main.swift` and re-run `task build:banco`.
  Every dado, rebate and lap derives from that one number
- The sheet takes two complete boxes at 18 mm and at 19 mm, so the layout
  survives either answer
