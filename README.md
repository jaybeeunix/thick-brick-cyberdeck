# Cyberdeck vertical case "Thick Brick"

A 3D-printable enclosure built around Framework Laptop 13 internals, a
Keychron K3 V2 keyboard, and a 12.3" 1920x720 ultrawide touchscreen.

Modelled parametrically in OpenSCAD. All real-world dimensions live in
`src/params.scad`; nothing else should contain a bare measurement.

## Bill of materials

| Part | Size (mm) | Confidence |
|---|---|---|
| [Framework 13 Mainboard](https://frame.work/products/refurbished-framework-laptop-13-mainboard-kit-amd-ryzen-ai-300-series?v=FRANTE0005R) | 226.9 x 104.83 | official CAD |
| [Framework 13 Battery (55Wh)](https://frame.work/products/battery?v=FRANBBAT01R) | 240 x 83 x 6.25 | official drawing |
| [Framework 13 Hinge Kit (L+R)](https://frame.work/products/display-hinge-kit?v=FRANFB0002) | 4.0 kg-f/cm, display hinge | official CAD |
| [TAODAN 360 torque hinge (L+R)](https://link.amazon/B0gM5n74C) | 0.3 N.m, 24 x 6.45 x 1.5 leaf, 4.15 closed leaf gap, 7.6 knuckle | measured |
| [Keychron K3 V2](https://link.amazon/B0299n7jQ) | 306.25 x 116.5 x 20.7 tallest (bottom case removed) | measured |
| [Zhaocailin 12.3" 1920x720](https://link.amazon/B0gGu0QaB) | 308 x 132 x 12.15 (23.49 at bump), 671 g | measured |
| [Momentary tactile switch](https://link.amazon/B0ca2FR4T) | 6.0 x 6.0 x 5.0 (incl. actuator), Y-aligned leads | measured |

Printer: Snapmaker U1, 270 x 270 x 270 mm, 4 toolheads, PEI bed to 100 C.

### Threaded heat-set inserts

| Insert | Modeled bore (mm) | Qty | Where used |
|---|---|---|---|
| M2.5 x 5 mm | `Ø3.5 x 5.0` | 5 | Mainboard standoffs (`body_left` / `body_right`, per Framework `tray.scad` bore) |
| M2.5 x 5 mm | `Ø3.6 x 5.0` | 8 | Display hinge `BASE_BRK` rail lands (`body_left` / `body_right`, 4 per side) |
| M3 x 5 mm | `Ø4.2 x 5.0` | 16 | Front cover flange (`body_left` / `body_right`: 3 right, 3 left, 5 top, 5 bottom) |
| M3 x 5 mm | `Ø4.2 x 5.0` | 4 | Divider stop pads (`body_left` / `body_right`) |
| M3 x 5 mm | `Ø4.2 x 5.2` | 6 | Display hinge `LCD_BRK` bosses (`screen_left` / `screen_right`, 3 per side) |
| M3 x 5 mm | `Ø4.2 x 5.0` | 4 | Keyboard hinge base leaves (`body` ledge, 2 per side) |
| M3 x 5 mm | `Ø4.2 x 5.0` | 4 | Keyboard hinge moving leaves (`kbd_tray` bottom face, 2 per side) |

**Totals:** `13× M2.5 x 5 mm` and `34× M3 x 5 mm` (`47` total; verify insert outer knurl OD against the modeled bore diameters in `src/params.scad`).

### Screws

| Screw | Head | Qty | Where used | Source / notes |
|---|---|---|---|---|
| M3 x 6 mm | Countersunk (CSK) | 16 | `cover_left` / `cover_right` → body flange (`3.0 mm` cover + `5.0 mm` bore) | Buy separately; must sit flush under closed screen |
| M3 x 6 mm | Countersunk (CSK) | 4 | `divider` → body stop pads (`2.0 mm` divider + `5.0 mm` bore) | Buy separately; must sit flush behind battery pouch |
| M3 x 6 mm | Pan / button / SHCS | 6 | Display hinge `LCD_BRK` → `screen_left` / `screen_right` (3/side) | Buy separately (Framework Hinge Kit ships without screws; factory laptop screws do not match M3) |
| M3 x 6 mm | CSK or low-profile | 8 | TAODAN keyboard hinges → body ledge (4) + `kbd_tray` (4) (`1.5 mm` leaves in `3.575 mm` recesses + `5.0 mm` bore) | Check whether included with TAODAN hinges; `2.075 mm` pocket headroom over each leaf lets CSK or pan/button heads sit flush when folded |
| M2.5 x 5 mm | Pan / button / low-profile | 8 | Display hinge `BASE_BRK` → body rails (4/side; `1.0 mm` plate + `5.0 mm` bore) | Buy separately (Framework Hinge Kit ships bare); `<= 5 mm` thread avoids bottoming, `<= 2.5 mm` head clears the `3.0 mm` rear pockets in `screen_left` / `screen_right` |
| M2.5 x 4–5 mm | Flange / wafer (or pan + M2.5 flat washer) | 5 | Framework Mainboard → 5 body standoffs (`1.1 mm` PCB over `1.0 mm` spigot + `5.0 mm` bore) | Buy separately (standalone mainboard ships bare; factory laptop `M1.6` screws do not fit M2.5 inserts; head/washer OD `>= 5.5 mm` needed to span `Ø4.4 mm` PCB holes) |
| M4 x 6 mm | Countersunk (CSK) | 4 | `screen_left` / `screen_right` rear wall → Zhaocailin panel (`75 x 60 mm` bosses, `2.4 mm` wall) | Check if included with panel (separate from the removable Pi-mount standoffs, which must be removed); `<= 6 mm` long gives `3.6 mm` engagement in `5.0 mm`-deep bosses |
| M2 x 3–4 mm | Pan / wafer (`<= 1.0 mm` head) | 1 | M.2 2230 WiFi card → `body_right` boss (self-threads into `Ø1.8 x 4.0 mm` plastic pilot) | Often included with M.2 WiFi card or Framework chassis (`M2 x 3 mm` T5); buy separately for bare OEM cards |
| KA2.0 x 6.0 mm | Countersunk (`Ø3.5 mm` head), self-tapping | 10 | Keychron K3 V2 → `kbd_tray` 10 stepped mount posts (`Ø1.7 x 5.0 mm` plastic pilots) | **Included with Keychron K3 V2** (reused from removed bottom case) |

**Totals:** `62` screws (`52` to buy or verify + `10` reused from the Keychron K3 V2). Note: the Framework Mainboard's onboard M.2 2280 NVMe standoff/screw stays pre-installed on the board itself and does not attach to the printed case.

### Dowels, pivot pins, spine bars, and magnets

| Part | Size (mm) | Qty | Modeled pocket / bore (mm) | Where used |
|---|---|---|---|---|
| Flat steel bar | `12 x 6 x 150` | 1 | `12.3 x 6.3 x 150.0` (`75 mm`/half) | Body bottom ledge centreline seam (`body_left` / `body_right`) |
| Flat steel bar | `7 x 5 x 120` | 2 | `7.3 x 5.3 x 120.0` (`60 mm`/half) | Keyboard tray centreline seam (`tray_left` / `tray_right`, hinge end + palm rest) |
| Steel dowel pin / rod | `Ø3.0 x 25` (`24–25`) | 2 | `Ø3.1` body cheeks (`25.8` span), `Ø3.4` legs | Kickstand foot pivots (`body_left` / `body_right`, inserted from `board_cav` into `4.0 mm` blind outboard pocket) |
| Steel dowel pin | `Ø3.0 x 20` | 4 | `Ø3.2 x 22.0` (`11 mm`/half) | 2× Screen housing bottom centreline boss (`screen_left` / `screen_right`) + 2× Body top centreline seam (`body_left` / `body_right`: top cover-flange rail + centre divider stop block) |
| Neodymium disc magnet ("Gridfinity") | `Ø5.95 x 1.75` (`6 x 2` nominal) | 4 | `Ø6.05 x 1.85` tight press-fit | Kickstand stowed retention (`body_left` / `body_right` slot ceilings + `body_kickstand` feet, 2 per foot at `y = 56.0`) |

**Totals:** `3` flat steel bars + `6` `Ø3.0 mm` steel dowel pins + `4` `Ø5.95 x 1.75 mm` Gridfinity magnets (`13` pieces total).

## Reference material

All third-party reference assets under `reference/` (~461 MB locally) are
**excluded from git via `.gitignore`** and are not required to build the STLs
(`src/*.scad` is self-contained). See [`reference/README.md`](reference/README.md)
for upstream repositories, pinned commit hashes, licenses, and DWG/PDF conversion
notes covering all four subdirectories:

- `reference/Framework-Laptop-13/` — shallow clone of Framework's official
  mechanical documentation (CC BY 4.0: mainboard, battery, display, hinges,
  and OpenSCAD mainboard tray coordinates)
- `reference/ExpansionCards/` — Framework Expansion Card OpenSCAD envelope
  and retrofit PCB drawings (CC BY 4.0)
- `reference/Keychron-K3-Official-CAD-3D/` — official Keychron K3 V2 CAD
  package (`dwg` / `stp`, plus LibreDWG-converted DXFs in `converted/`)
- `reference/renders/` — locally rasterized PNG crops from Framework PDFs

---

# Architecture (v2 - vertical)

**This is not a clamshell.** The mainboard and the battery are stacked face to
face and stood on edge, forming a flat slab **body** that stands on the desk.
The display hangs on the **front** of that slab from a hinge along its top
edge; the keyboard hinges off the **bottom** and folds down flat onto the desk.

**The display does not flip.** Its back faces the battery/mainboard stack and
its glass faces forward, in use and folded shut alike. Shut, the keyboard tray
folds over the glass with the keys pointing at it - a laptop's closed
position, rim to bezel. Open, you fold the keyboard down and the panel is
already facing you.

| | Size | Notes |
|---|---|---|
| Body | 312.8 w x 28.8 deep x 168.75 high | the standing slab |
| Folded package | 312.8 x 168.75 x 81.29 | 4.29 L envelope |
| Standing, deployed | 312.8 wide x 296.0 desk depth x 168.75 high | incl. keyboard and feet |

Against v1's clamshell (312.8 x 227.7 x 61.1, 4.35 L) the carried package is
**3% smaller in volume and 27% smaller in plan**, and a different shape - a
thick slab rather than a wide tray.

Most of that volume win arrived late, from reading the mainboard drawing: the
board's real envelope is 5.75 mm, not the 12 mm that had been guessed, and
since the board's thickness now sets the body's depth directly that took
6.25 mm straight off the machine. See **Reading the mainboard drawing**.

![Open](build/body_assembly_iso.png)

Side elevation, which is where the kinematics are legible - body plumb, panel
hanging on its front, keyboard flat on the desk, feet out the back
(`build/body_assembly_side.png`).

## Coordinates

    X  across the case, centred.
    Y  0 at the REAR outer face, increasing FORWARD toward the user.
    Z  0 at the desk, increasing UP.

The mainboard is rotated so its **rear edge points up** and its **underside
points rearward**. Two consequences, and both are the point of the exercise:

- the laptop's **bottom intake becomes a rear intake**, breathing open air
  behind the machine instead of a desk surface;
- the laptop's **rear exhaust becomes a top exhaust**, which is where hot air
  was trying to go anyway. Standing the board up is the only change that makes
  both of those true at once.

### The board's x is negated, and the minus sign is forced

Framework's board `y` maps to case `z`. Framework's board `x` maps to case
`x` **negated** - `function mb_cx(x) = -x` in `params.scad`.

That is not a convention, it falls out of the handedness. The board frame
(x right, y to the laptop's rear, z out of the component face) is
right-handed, and so is the case frame. Placing the board with its component
face forward and its rear edge up pins two axes, and the third follows:

    x_board = y_board x z_board = (+z_case) x (+y_case) = -x_case

Earlier versions of this model copied the board's x across unchanged, which
is a **reflection rather than a rotation** - it builds a mirror-image machine
with the M.2 card, the fan and the exhaust all on the wrong side. Nothing
mechanical catches that: the part is manifold, the bounding box is right, it
slices and prints. What catches it is looking at the thing.

The check that does catch it numerically: the two body halves are asymmetric
(exhaust duct, two front-open left USB-C port pockets, and open-top left
keyboard cable trench on the left; front-open M.2 pocket and filleted
connected rear-open right expansion bays on the right), so their volumes differ
cleanly (`body_left` is smaller with the deep USB-C pockets and open-top
keyboard cable trench, while `body_right` retains the M.2 boss). If
the exhaust and M.2 boss swap sides, the model is mirrored.

### Which side is "left"?

One convention, stated once, because getting it wrong in prose turned out to
be as easy as getting the mirror wrong in geometry - this project managed
both, in that order.

**Left and right always mean as the machine faces you.** The viewer stands at
+y looking along -y with +z up, so `right = direction x up = -x`:

    viewer's LEFT  = +x_case = -x_board
    viewer's RIGHT = -x_case = +x_board

Note that this is the *opposite* of reading the model's x axis as though it
pointed right, which is the natural mistake. Two consequences worth having
written down, and they fall out conveniently:

| | board | case | as it faces you |
|---|---|---|---|
| fan and exhaust | -x | +x | **left** |
| M.2 WiFi card | +x | -x | **right** |

One job per rail.

## The depth stack

Folding the pack over the board halves the plan footprint and costs about 9 mm
of thickness:

| | mm | |
|---|---|---|
| rear wall | 2.40 | vented |
| **intake plenum** | 8.00 | standoff height, see thermals |
| board + components | 5.75 | PCB 1.1 measured + 4.65 of clearance [FW-DXF] |
| divider | 2.00 | separate plate, not integral |
| battery (swollen) | 7.25 | 6.25 max-at-1k-cycles + 1.0 |
| clearance + cover | 3.40 | |
| **body** | **28.80** | |

The pack **never touches the board**. A solid divider plate stands between
them. A lithium pouch cell is not a structural member, and the way to not load
one is to put a plate in front of it, not to hope.

The divider is a **separate front-loaded part, not moulded in**, for an
assembly reason: the board has to go in before the pack does, and an integral
divider would seal the board chamber shut. Instead of a ship-in-a-bottle
perimeter slot (which could not pass through the smaller pack-chamber opening
after the halves are joined), it drops straight through the pack opening onto
five integral stop pads in the board chamber and bolts down with 4 countersunk
M3 screws. An open bottom-left corner notch (`x [67, 122]`, `z [20.65, 42.50]`,
`R3.0` inner corner) routes the battery cable straight to the mainboard's
`BATTERY CONN` (`x [79.25, 102.95]`, `z [32.96, 41.16]`) and allows divider removal
without unplugging the pack, while integral 5.5 mm cradle rails on the front face
retain the pack (`bat_over_mb_z = 4.5`, `bat_z = 36.46..119.46`, keeping the
bottom-centre mounting ear inside `pack_cav` and the top cradle segmented
into five sections leaving 22 mm notches around the four top retention tabs at
`x = ±86, ±25 mm`).

## The width budget

Folding the pack over the board leaves the 226.9 mm board inside a 308 mm
cavity - 40.55 mm of clear width down each side. In v1 the keyboard ate that
width. Here it is spent to the millimetre:

| | mm | |
|---|---|---|
| side rail | 25.00 | solid full-height column, carries **both** hinge mounts |
| cover flange | 8.00 | land the front cover screws into |
| slack | 7.55 | pack clearance and the divider's capture lip |

This is the tightest budget in the design, because the pack is 240 wide and the
display fixes the case at 308. It is also the single biggest dividend of the
new layout: in v1 the hinge mounts had nowhere to go that something else did
not already want.

**One casualty.** The M.2 WiFi card hangs **25.2 mm past the board's +x
edge** - Framework's own tray reaches a tongue out to meet it - so it lands
inside a side rail, and because board +x is case -x that is the **right**
rail as the machine faces you. The rail is pocketed for it, open straight
through to the front face (`y = 2.40..28.80`, rounded with `r = 2.5 mm`,
hidden behind the closed screen) so the card can tilt in cleanly and the M2
screw and U.FL antenna snaps are directly accessible from the front, then
closed flush by `cover_right`'s rebated overlap flange (`x -149.65..-128.90,
z 26.13..58.63`, `3.0 mm` perimeter shelf). The pocket sits below the lower
expansion bay and hinge pad, clearing the right cover screws (`z = [23.5, 68, 114]`).

## The height chain

Unlike the width, where the panel and the pack fight over every millimetre,
the height is set entirely by how the leaves fold - and every link is forced:

| | mm | why |
|---|---|---|
| ledge | 13.55 | the keyboard hinge must sit at least the tray's own half-thickness (11.55) off the desk or the tray cannot lie flat; 2 mm above that is the rake |
| clearance | 0.40 | |
| **`scr_rise_extra`** | **18.00** | lifts the panel clear of the folded-down keyboard so it can tilt at all - see below |
| panel | 136.80 | hangs on the front, so its bottom edge has to clear the top of that ledge - it cannot overlap it |
| **body** | **168.75** | |

The board's own 104.83 sits inside that with 29.56 mm of exhaust plenum above
it (22.86 mm above the 6.70 mm-proud exhaust shroud) and room below, so the mainboard is not what sets the height.

## The display hinge is a service joint, not a tilt

The panel is the machine's front face. The hinge along its top edge exists so
the whole display can swing up and clear of the front cover **without
unplugging the single USB-C** that carries its power, video and touch.

It is **also** a viewing-angle adjustment, but only because of a deliberate
18 mm added to the body's height. At the natural minimum the panel's bottom
edge starts 3.5 mm *below* the top of the folded-down keyboard tray, and the
swing is blocked at 0 degrees - the panel's bottom-front corner sweeps forward
on a 129.7 mm arm straight into the keyboard. `scr_rise_extra = 18` lifts it
6.85 mm clear and the tilt opens up completely:

| `scr_rise_extra` | body | package | swing |
|---|---|---|---|
| 0 | 150.75 | 3.83 L | 0 deg - blocked |
| 15 | 165.75 | 4.21 L | clear to 90+ deg (3.85 mm above tray) |
| **18** (set) | **168.75** | **4.29 L** | **clear to 90+ deg (6.85 mm above tray; 125 deg service)** |
| 25 | 175.75 | 4.47 L | clear - buys nothing more |
| 35 | 185.75 | 4.72 L | kickstand stops stowing |

So ~12% of package volume for a panel that tilts comfortably clear. The keyboard tray grows with
the body, from 121.3 to 155.2 mm, so it still covers the panel completely when
shut - the extra is a blank lip.

Service swing with the keyboard held clear reaches **125 degrees** on the
modelled stepped rear screen housing (verified collision-free in
`src/check_clash.scad`; the bare Framework hinge kit itself stops at 165.8).

**What it does buy:** not flipping retires the problem that dominated the
previous pass. A panel that flipped 180 degrees needed 180 degrees of hinge
and the Framework kit stops at 165.8. A panel that stays put needs almost
none, so the 165.8 limit is now slack rather than a constraint, and the
machine's heaviest single item sits at mid-height instead of 200 mm up - which
is where most of the stability margin below comes from.

**Where the panel ends up:** centre **100.4 mm above the desk**, tiltable. A
seated user still looks down at it - this is a deck, not a monitor - but the
tilt is now available to meet them.

`build/opt_A_low.png` and `build/opt_B_raised.png` are the two side
elevations, the second being the configuration now set, with the panel tilted
25 degrees.

### Where the knuckle goes

Easy to miss, expensive to get wrong: the hinge knuckle is **14.15 mm
through**, the panel is a solid glass slab 308 of the case's 312.8 mm wide, and
the screen housing has 2.4 mm of material outboard of it. **There is nowhere
in the screen's outline to hide a knuckle.**

What the screen does have, exactly where the hinges go, is the void beside the
panel's rear bump: outboard of x = +/-65.25 the bump is absent and there is
11.34 mm of clear depth behind the panel. So the axis sits

- **in Y** on the panel's rear face plane, with the knuckle straddling it -
  rear half notched into the body's top rail, front half in that screen void;
- **in Z** one knuckle-radius below the top of the body, so nothing stands
  proud of the closed package.

`BASE_BRK` is a `1.0 mm` vertical plate in XZ recessed `1.20 mm` into the
body's front face (`y = 27.60` on both sides), with its 4-bolt row `18.55 mm`
below the pivot at `z = 143.125` — leaving **27.6 mm of solid rail** behind
each pad.

The keyboard axis sits on the tray's **front-bottom edge** (`y = 81.29, z =
13.55`), which sends the sweep up and back so the swing relief shrinks to `r =
4.20 mm` for the knuckle only and both TAODAN M3 bolt holes land on solid ledge.

## The keyboard

Hinged at the bottom front on a forward **ledge** that runs out to the folded
package's front face - so the closed object is a clean slab, the keyboard's
front edge is backed by plastic rather than exposed, and the mass sits low,
which is the one place mass helps a standing machine.

The axis sits **13.55 mm** up on the tray's front-bottom edge (`y = 81.29`),
giving a **`5.01°`** tray rake (`95.01°` swing, well within the TAODAN 360°
hinge's range) plus the K3's own `2.75 mm` rake.

The tray **fully contains** the keyboard - rim level with the tallest keycap,
not keycaps standing proud. Shut, that rim is what faces the panel, so the rim
touches first and the keycaps never reach the glass. A soft lip on the rim is
wanted: keycaps against glass is how a panel gets scuffed over a few hundred
open/close cycles.

The tray is also taller than the keyboard needs — **`155.2 mm`** against a
`122.1 mm` minimum (`116.5 + 2×0.4 + 2×2.4`), with `13.0 mm` reserved at the
rear for a right-angle USB-C plug — so that shut it covers the panel
completely, including the hinge band above the glass, leaving a **`20.1 mm`**
palm rest in front.

The keyboard leaf is light: `0.546 kg` on a **`77.6 mm`** arm = **`0.416 N.m`**,
held by the measured **TAODAN 360° torque hinge pair** (`0.600 N.m`, margin **`×1.44`**).

## The keyboard tray

Modelled in the **closed pose, in case coordinates**, so it shares a frame
with the body. That is worth doing for one reason: putting the tray anywhere
in its travel is then a single rotation about the hinge, which makes an
interference check cheap - see below.

Which way round the keyboard sits is an ergonomic choice with a clear answer.
The hinge end becomes the **rear** when the tray folds down, so putting the
keyboard near the hinge end (behind the `13.0 mm` right-angle USB-C plug bay)
leaves the spare **`17.1 mm`** at the far end, under the user's hands. That is
a palm rest. The other way round would put a blank
strip between the screen and the keyboard and push the keyboard further from
a touchscreen you have to reach over it.

Thickness, from the outside in:

| y | |
|---|---|
| 81.29 | outer face - and the underside once the tray folds down |
| 78.89 | floor inner face; the **posts** stand up from here, 5.00 to 10.40 |
| 67.69 | top of the keyboard's own case. **The palm rest is level with it** |
| 58.19 | rim, level with the **tallest point on the board** |

The tray is `312.80 mm` wide (flush with the body and screen), keeps square
open-pose rear corners at `z = 13.55` to sit flush with the body's base ledge,
and extends the base's `6.0 mm` vertical front-left/front-right fillets
uninterrupted up along the closed front (= open underside) edges (matched
internally by `3.60 mm` floor-corner fillets in `kbd_pocket()` to maintain
`~2.4 mm` wall). The palm rest is cut down to the keyboard's case height rather than left at
the rim, with both side walls chamfered down over `30 mm` and the top-front
wrist edge rounded with a `6.0 mm` ergonomic fillet (`tray_palm_r = 6.0`,
clearing the palm-rest steel spine slot by `2.2 mm` and leaving `7.6 mm`
vertical front face down to the desk). Resting your palms in a 9.5 mm well
would be worse than having no palm rest at all.

**The pocket is sized from the tallest point, 20.7 mm, not the back row.**
Re-measuring with the bottom case off found the high point toward the FRONT
of the last row, not at the back - so the original 21.5 / 18.75 pair was read
back-tall / front-short and is the wrong way round. The rake's *sign* is
therefore unconfirmed, and nothing structural leans on it any more:
`kbd_h_max` sets the pocket and the rim, and `kbd_h_rear` / `kbd_h_front`
survive only to estimate the angle under the hands. Measuring the keycap
tops at both ends with the case off would settle it.

### The moving leaf goes on the bottom face

Not the front face, and the reason is where the screws have to go. From the
bottom they run **up** into the solid end of the tray, where a local boss
costs nothing. From the front face they would have to pass through a 2.4 mm
floor and straight into the space the keyboard occupies.

That in turn sets the tray's internal layout: the hinge bosses run up to `z =
23.125` (and with the `13.0 mm` rear right-angle USB-C plug bay, the keyboard
pocket starts at **`z = 28.95`**).

The leaf is 24 mm from the axis and the tray is **`23.1 mm`** deep, so the
recess runs nearly the full depth of the bottom face - as close to
designed-for as this gets.

### The K3's port is centred, and it costs a palm rest

[MEASURE] centred on the keyboard's back edge, bottom edge **4.65 mm** above
the keyboard's underside with the bottom case off. Port at `x 0, y 71.04 ..
74.24`, comfortably inside the cable trough (`kbd_trough_y = [68.04, 78.24]`).

Measured directly rather than derived, which is worth doing: it had been
inferred as 6.51 (measured with the case on) minus the 2.0 mm drop = 4.51.
The 0.14 difference says the drop is nearer **1.86** than 2.0. Within
rounding on either figure and nothing downstream cares - but the port no
longer depends on which is right, and `kbd_drop` is now the softer of the
two numbers, since it is what sets the tray's thickness.

Centred is the awkward part, because the body's cable channel comes down the
clear strip beside the board at x 117.0. The cable crosses those ~117 mm
**inside the tray**, in an open-top trough behind the keyboard on the left
half only (keeping the right half solid and eliminating the wide unsupported
overhang), and then drops internally through the tray's bottom edge
(`x = +103.5..130.5`, `y = 58.19..78.89`) straight into the open-top trench in
`body_left`, leaving the outer front face of both `tray_left` and the body base
(`y = 78.89..81.29`) completely sealed in either pose.

It also sets how far forward the keyboard sits. A straight plug needs ~24 mm
behind the back edge and a right-angle ~13, against the 6.1 the hinge bosses
alone would have left:

| | |
|---|---|
| keyboard pocket | `z 28.95 .. 146.25` (hinge bosses to `23.125`) |
| palm rest | 17.1 mm, down from 24.0 |

So **a right-angle plug is a requirement here, not a preference**, and the
palm rest pays 6.9 mm for the port being where it is.

Knock-on: the tray's lower spine bar sits below the lateral run at `y = 59.5`
(`x = ±60`, while the high one sits at `70.0` in the palm rest forward of
`67.69`), and the centred USB-C plug bay (`x = -16..+36`, extended `+20 mm` on
the left) opens straight up to the top rim across the lower spine channel for
drop-in plug access with zero overhangs while keeping the full-height outer rear
wall (`z = 13.55..15.95`) intact and the lateral run (`x = +36..+130.5`) above
`tray_spine_lo`.

### Interference, checked rather than eyeballed

`src/check_clash.scad` intersects the solids with either leaf rotated to any
angle (`mode="kbd"`, `mode="scr"`, `mode="scr_kbd"`). An empty result is a
pass; a render will happily show two parts occupying the same millimetres and
look fine.

| check | angle(s) | result |
|---|---|---|
| `mode="kbd"` (tray vs body) | `0` (shut) | zero-thickness contact patch (`0.0 cm3`) - the tray lands **on** the ledge, by design |
| `mode="kbd"` (tray vs body) | `5, 20, 45, 70, 95` | empty, clear throughout |
| `mode="scr"` (screen vs body + covers) | `0, 10, 25, 45, 90, 110, 120, 125` | empty - stepping the upper-rear shell down at `z = 155.0` clears full **125 deg** service swing |
| `mode="scr_kbd"` (screen vs tray) | `(0, 0)`, `(0/25/90, open)` | empty, clear closed and deployed |

The contact at 0 is wanted: the tray closes down onto the ledge rather than
hanging off the hinge. It cannot bind, because opening lifts the rear of that
face away immediately.

A warning for anyone re-running it: OpenSCAD writes **no output file** when
the result is empty, so a loop that reads the STL afterwards will happily
report the previous angle's result. Delete the file between runs.

## Standing stability

A clamshell cannot fall over. A 166 mm slab standing on a 29 mm body edge, with a
**touchscreen** the user is invited to push on, can. This deserves arithmetic,
not optimism.

Standing mass 1.936 kg on an 81.29 mm base (rear face to the front of the
ledge). Centre of mass 27.8 mm forward of the rear face, 89.5 mm up.

| | Force at the top of the screen |
|---|---|
| Tip forward | 6.13 N, plus the keyboard tray anchoring it |
| Tip backward, **bare** | 3.18 N |
| Tip backward, feet out | **10.0 N** |

10 N is a kilo - well past anything you would do to a touchscreen on purpose,
and it only costs a 59.5 mm foot. This is the dividend of not flipping the
panel: when the display was swinging up to 273 mm, the same geometry bought a
third of this and the bare figure was 1.93 N.

**Kickstand**: two 8 mm-thick flip-out feet pivoting on X-axis steel pins at
the bottom rear edge (`ks_pivot_y = ks_pivot_z = 4.0`, above the 2.4 mm floor)
and swinging a full 180 degrees - stowed they lie flush in slots in the
**underside**, deployed they lie flat on the desk 59.5 mm behind. Flat at both
ends of the travel, so there is no angle to hold and nothing to collapse. Each
foot is held shut by a pair of tight-fit (`Ø6.05 × 1.85 mm`) recesses for
measured **`Ø5.95 × 1.75 mm`** Gridfinity magnets (`y = 56.0`, opposite polarity
between slot ceiling and foot top, leaving `3.30 mm` solid ledge above the
ceiling pocket), paired with a concave `R25` support-free finger depression in
the base ahead of each slot (`9.0 × 5.5 mm`, `19.2–43.6°`) and a matching
`2.20 mm` fingertip grab lip on the kickstand nose (`3.2 mm` catch recess).
The pivot pins install from inside the board chamber through open inboard cheek
bores into 4 mm blind outboard pockets before the mainboard goes in, and each
foot prints lying on its side so the pin bore is vertical and layers run along
the bending load.

They started on the rear face and moved. On the rear face the tracks ran
straight through the mainboard's own mounting bosses, and there is no x where
they fit - the bosses sit at +/-111 and the M.2 boss at +138.65 leaves no 17 mm
window on the right. The underside is empty by comparison (the only thing down
there is the spine bar on the centreline) and it leaves the whole rear face
free for intake.

**The cost of standing up:** deployed desk depth is 293.0 mm including the
keyboard, against a real Framework 13's 229.

## Reading the mainboard drawing

`reference/.../2D/fw_main_pcb_generic_2_w_fan_{1..4}.dxf`, read as vectors
with `tools/dxf_views.py` and `tools/dxf_circles.py`. This had been listed as
"next job" since v1 and it unblocked four things at once.

**Datum.** Fixed by the four D4.4 mounting holes, which land on `tray.scad`'s
coordinates exactly, and confirmed by a D0.2 origin marker the drawing carries
at (0, 0). Every figure below is in Framework's board coordinates.

**Component heights** - sheet 3, "Limit Area". The one that mattered most:

| | |
|---|---|
| Top of PCB | H = 3.0 over the main area, 2.4 along a bottom strip, 0 at the edges |
| Bottom of PCB | H = 1.0 |
| Fan | 4.2 above the PCB top, 1.1 below it, air gaps 0.45 / 0.6, total height 5.4 |

So the fan, not the general component field, sets the clearance on both faces:
**4.65 forward, 1.70 rearward**. With the PCB measured at 1.1 mm the board's
envelope is 5.75 mm, against the 12 mm that had been guessed - and since this
number sets the body's depth directly in a vertical layout, correcting it took
6.25 mm off the machine for free.

The fan numbers carry their own consistency check: 4.2 + 1.1 = 5.3 against a
stated overall height of 5.4, which says the fan sits in a **cut-out** in the
board rather than on top of it - and holds to 0.1 mm *without* the board
thickness in the sum. Had the board belonged in that sum, measuring it would
have broken the check.

**Fan.** R33 centred on (-56.500, 33.330) - a D66 circle on sheet 2 and an R33
arc on sheet 4, agreeing to three decimals. Two independently drawn sheets
matching is the same cross-check that validated the hinge bolt pattern.

**Exhaust.** Three outlets, each 19.2 wide with 3.6 mm ribs, spanning 64.8 mm
from board x -89.0 to -24.2 - **case x +24.2 to +89.0**, which is left of
centre as the machine faces you - in a shroud standing **6.70 mm proud of the
PCB's rear edge** (`board_y = 84.53`, `z = 141.99`, with the inner outlet lip
at `81.40`). 64.8 matches sheet 4's `6.7` protrusion and "UMA fan size:
64.8 x 18.06 x 6.54, pitch 1.2 mm" exactly.

It blows along the board's +y - which in this case is **straight up**. The
whole vertical architecture was argued for on the guess that it would.

**Expansion bays.** Four USB-C connectors, two per side, on the board's left
and right edges, 12.84 mm along y, centred at y 15.95 and 56.55. In case
coordinates that is **z 73.41 and 114.01** - the middle of the side rails, not
near the top as previously assumed. Two per side, so these are the one
feature the mirror does not move.

### The cards do not reach

From `github.com/frameworkcomputer/ExpansionCards`: the released OpenSCAD
model bounds at exactly **30.00 x 32.00 x 6.80 mm**, and the retrofit PCB
drawing confirms the internals. So the opening through a side rail would be
**30.0 (z) x 6.8 (y), 32 deep in x**.

Which answers the question and replaces it with a worse one. A card has to
span from the board's edge, where it plugs in, out to the case's face, where
its port has to be reachable. Even with the 2.47 mm exposed USB-C plug neck
from Framework's printable case (`|x| = 115.92` inner card face):

    case outer face   |x| = 156.40
    board edge        |x| = 113.45  (+2.47 plug neck -> 115.92)
    reach needed            42.95   (40.48 from card inner face)
    card length             32.00   (card outer face at |x| = 147.92)
    card ends recessed by    8.48 mm

**The cause is structural, not an oversight.** The case is 312.8 wide because
the *display* is 308; the board it has to reach is 226.9. A Framework 13 is
about 296.6 wide, which leaves ~2.9 mm of wall past a seated card - so this
case is ~8.1 mm per side wider than the cards were designed for, and the slack
lands exactly where they live.

Nothing in the width budget absorbs it. Narrowing the rails below the hinge
bracket's 24.80 breaks the hinge mounts; moving the board off-centre breaks
one rail for the sake of the other. A straight 8.48 mm tunnel is not a
workaround either - it is only 6.8 mm tall, so a USB-A or HDMI plug's
overmould cannot get down it.

Three ways out produce three different cutouts:

| | |
|---|---|
| **Internal only** | The display and keyboard cables plug straight into two bays and no external opening is cut at all. Simplest, and it is what the machine actually needs - but it gives up user-swappable ports. |
| **Stepped pocket** | Card guide inboard, flared window outboard so slim plugs clear. Keeps USB-C and compact cards usable; deep shrouded sockets still lose to thick overmoulds. |
| **Panel-mount pigtails** | Short cables from the bays to connectors mounted anywhere on the case. Full-depth usable ports, at the cost of two or four cables and losing the card format. |

**Modelled:**

- **LEFT bays are used internally** - display in the upper (`z 115.51`), keyboard
  in the lower (`z 74.91`). While the connectors need no external opening, the
  nominal `15.55 mm` `board_cav` strip (`x 113.45..129.00`) is too tight for
  right-angle USB-C plug overmoulds and bend relief, so below the display
  hinge (`z 2.40..138.925`) the left rail inner face thins `5 mm` outboard
  (`left_rail_relief()`, `x 129.00 -> 134.00`, giving **`20.55 mm`** past the
  PCB edge) and cuts **two front-open rounded pockets** (`left_bay_pockets()`,
  `x [117.5, 137.0]`, `z [57.5, 87.5]` and `[102.5, 129.5]`, `r = 2.5 mm`,
  hidden behind the closed screen) giving **`23.55 mm` of clear width past
  the PCB edge** (`7 mm` shallower than earlier straight-plug pockets) while
  leaving a `19.40 mm` outer column and clearing the relocated left cover
  screws (`z = [39.0, 95.0, 135.5]`). Both left USB-C pockets are closed flush
  by one continuous rebated flange on `cover_left` (`x 128.90..140.00,
  z 54.5..132.5`, `3.0 mm` shelf plus bearing on the `15 mm` inter-bay bridge).
- **RIGHT bays use a connected rear-open step and rear access windows with middle-half finger grips.** Through the right rail (`x
  [-156.40, -129.00]`, at `z 74.91` and `115.51`), each bay keeps an inboard
  **30.8 x 9.25 mm card guide** (`y [6.435, 15.685]`, centred on LOTES `CH0.50`
  `y = 12.00` with `+1.80 mm` rearward relief toward the back of the case for
  taller Expansion Cards such as the Framework Ethernet card, separated by a
  `9.8 mm` guide web), **4 Framework-spec alignment
  rails** (`|x| = 122.0..144.5`, `1.00 mm` protrusion / `28.80 mm` tip-to-tip,
  `y = 11.385..12.605` with `45°` support-free lower bevel and `1.50 mm` tapered
  lead-in ramps at both ends — retaining cards in Y), **two rear-open access
  windows** (`x [-146.92, -129.00]`, `y [0.00, 6.435]`, `r = 3.0 mm` inboard
  corners) whose **middle half in Z (`15.40 mm` centered) extends further inboard to `x = -115.92`**
  (`r = 4.0 mm` corners, flush with the inner end of the `32 mm` card for a
  fingertip extraction grip while leaving `13.92 mm` of solid rear wall to the
  intake vents at `x = -102.0`), and a **12 mm open-top inboard
  cradle** (`x [-129.00, -117.00]`, `29.92 mm` total continuous card guidance)
  whose upper and lower quarters stay closed from behind.
  Outboard (`|x| = 146.92..156.40`, `9.48 mm` deep so **1.0 mm** of
  each card stands proud), both bays open into **one connected step carried
  through the rear face** (flat shelf `z [57.86, 132.56]`, `y [0.00, 20.00]`;
  outer lip `z [54.86, 135.56]`, `outer_lip_y1 = 23.00` with `6.0 mm` outer
  corners), swept continuously around the top, front-beam (left when facing
  the right side), and bottom edges with a `r_in = 1.5 mm` inner concave +
  `r_out = 3.0 mm` outer convex fillet (`r_c = 3.0 mm` mid-shelf corner
  radius). This leaves the continuous `8.80 mm` front rail beam (`5.80 mm`
  flat outer face) intact and gives unobstructed rear/side plug access while
  clearing the front-open rounded `26.5 mm` M.2 2230 WiFi pocket
  (`x [-146.65, -109.45], y [2.40, 28.80], z [30.63, 57.13]`, `r = 2.5 mm`) by
  **2.37 mm**.

Two jobs divide cleanly by rail: **left** carries internal display and keyboard
wiring plus the keyboard cable tunnel; **right** carries the M.2 pocket and the
connected rear-open right expansion bays.

### The keyboard cable, routed

Modelled from the lower-left bay at case x +113.45, z 74.91:

    down into base trench         x +103.5..130.5, z 3.10..13.55 open upward
                                  (y 2.40..78.89; front base wall y 78.89..81.29 sealed;
                                   upper flange notch inset x +104.5..128.9 into pack_cav)
    up through tray crossing      y 58.19..78.89 into the tray trough (tray front wall sealed)

Opening the entire base run upward (`z 3.10..13.55` across `y 2.40..78.89`) gives
the cable full vertical and fore-aft slack when folded closed without punching
out through either the front of the base or the outer face of `tray_left`, and it prints upward with zero overhang.
Four clearances checked in `params.scad` and all pass: floor/ledge/sealed front wall, the
kickstand boss, the keyboard hinge, and the spine bar.

The kickstand tracks moved from x +/-120 -> +/-100 -> **+/-89** to make room -
at 100 `ks_boss` stopped at 113.4, leaving only 18.2 mm to the keyboard hinge
(131.6). 89 stops `ks_boss` at 102.4 (opening 29.2 mm for the 27.0 mm channel)
while still clearing the spine bar (`+/-75`), and a 178 mm stance on a 312.8 mm
body is ample laterally; the tipping analysis is fore-and-aft, not sideways.

### The display plugs into the top-left bay

Case **x +113.45, z 115.51**. Nearest the fan exhaust, which is the same as
saying nearest the top of the case, which is where the display hinge is.

It also keeps one job per rail: the exhaust and the display's cable on the
left, the M.2 card on the right.

**Thermally this is fine, which is worth checking rather than assuming.** The
bay sits 24.5 mm to the side of the exhaust's nearest outlet and 28.0 mm
*below* the outlet face, and the exhaust discharges upward - so the bay is
beside and under the plume, not in it. The cable then climbs to the hinge
inside the rail, with solid plastic between it and the plenum.

**It also settles the panel's x convention by elimination.** The panel's
USB-C is specified 88.75 mm "from the panel's left edge" with the plug
extending leftward, and whose left was never written down. Routing to a left
bay only makes sense if that is the viewer's left - otherwise the cable would
cross the full 308 mm of panel to get here. So: connector at case `x +65.25`,
`z 81.025`, and a straight plug with a `Ø5.0 mm` round cable enters the
`88.75 x 46.675 x 11.34 mm` empty void beside the bump (`+34.5 mm` rise /
`48.2 mm` lateral to the bay).

**Option A crossing (modelled):** instead of pinching across the 1 mm closed
gap mid-back, the cable climbs inside the screen's left void and crosses just
below the left hinge barrel (`z 141.5..155.5`, leaving `3.8 mm` below the barrel
at `z 159.28`) through an aligned `10.5 x 14.0 mm` vertical rounded slot in
`screen_left` (`x 110.5..121.0`) and an open-top `9.5 mm` rounded-bottom U-notch
in `cover_left` (`x 111.0..120.5, z 141.5..157.5`, opening upward into the
barrel corner notch so `cover_left` can be removed without unplugging the cable
while keeping `>= 9.0 mm` clearance to adjacent cover CSK screws) — then passes
into `board_cav` through
an open top-left corner notch in `divider` (`x 111.0..120.6, z 143.0..157.95`,
`9.6 x 14.95 mm`, clearing the `(106, 146)` M3 CSK rim by `2.0 mm`).


## Thermals

Better than v1, and now aimed rather than hoped at.

- **Intake**: 8 mm plenum over the full area of the board's underside, fed by
  a grille across the whole rear face. Deliberately *not* narrowed onto the
  fan - the plenum is one shared volume, so air entering anywhere reaches the
  inlet, and spreading the field cools the board as well as feeding the fan.
  In v1 this gap existed to make room for a splice plate; that structure is
  gone and the airflow argument is the one that survives.
- **Exhaust**: an integral **exhaust duct** channels air upward from the
  three outlets (`x [19.8, 22.2]` and `[91.0, 93.4]` baffle walls plus a
  horizontal rear-plenum recirculation blocker at `z 144.99..147.39, y <= 8.7`,
  clearing the real `6.70 mm`-proud shroud at `z 143.49` by `1.50 mm`)
  straight out six top grille slots matched to the three 19.2 mm outlets
  across two Y rows (`y = 6.5, 12.0`), closed on the front by the divider.
- The pack is **out of the air path entirely** - behind a solid divider, with
  the board's whole component envelope in front of it, and the fan exhausting
  up rather than forward. What is left is heat soak through 2 mm of plastic,
  which argues only for keeping the pack away from the heatsink. It sits
  17.33 mm clear at the top (`bat_over_mb_z = 4.5`, `bat_z = 36.46..119.46`).
- A rear intake on a vertical face also collects far less dust than an intake
  on the underside of something sitting on a desk.

An optional **intake shroud** guiding incoming air from the rear grille
directly onto the fan inlet can be added later if load thermal testing shows
recirculation inside the lower plenum.

## Part splitting

312.8 mm still exceeds the 270 bed and rotating does not help (a 312.8 x 168.75
rectangle needs 341 mm of square bed at 45 degrees). One vertical seam on the
centreline, same rule as v1: **each hinge mount stays wholly within one half**,
so no joint carries hinge torque.

| Piece | Printed size (mm) | Fits 270 bed |
|---|---|---|
| Body half | 156.7 x 169.1 x 81.3 | yes |
| Cover left | 100.2 x 152.9 x 3.0 | yes |
| Cover right | 190.0 x 152.9 x 3.0 | yes |
| Divider | 241.7 x 136.2 x 7.5 | yes, one piece (incl. cradle rails) |
| Kickstand foot | 8.0 x 67.6 x 16.0 | yes, print two on edge |
| Power button cap | 7.8 x 7.8 x 3.15 | yes, print upright on brim |
| Power button retainer | 8.5 x 6.5 x 13.1 | yes, print on front face |
| Tray half | 156.7 x 155.5 x 23.1 | yes |
| Screen left | 160.7 x 137.1 x 27.4 | yes (incl. 4 mm top Y-lap tab) |
| Screen right | 156.7 x 137.1 x 27.4 | yes |

*(Printable sizes above include PETG `shrink_scale = 1.002` across each bed's XY axes.)*

**Left and right mean as the machine faces you**, here as everywhere else -
so `part="left"` is the half at case +x. Naming the halves by the sign of the
model's x axis would hand you a part labelled "left" that goes on the right,
which is the prose version of the mirror bug above. The check when the two
come off the bed: **the left half carries the exhaust duct, left USB-C port
pockets, and open-top keyboard cable trench; the right half carries the
connected rear-open expansion bays and the front-open M.2 pocket** with its
flat-topped M2 WiFi boss (+1.49 mm above PCB top).

**The seam got much easier.** In v1 the keyboard and board covered the whole
interior and there was almost nothing on the centreline to bite on; the ties
had to be improvised into two scraps of dead volume. Here four ties fall out
of parts the design needs anyway (plus one pair of alignment dowels):

| | Tie |
|---|---|
| Bottom | steel spine bar, 12 x 6 x 150, blind slot in the solid ledge - right where the keyboard hinge feeds torque into the seam |
| Top | **2× `Ø3.0 × 20 mm` steel dowel pins** (`Ø3.20 × 22.0 mm` blind bores, `11.0 mm`/half, reusing the screen's BOM pins) in the top cover-flange rail (`y = 20.975, z = 163.55`) and the centre-top divider stop block (`y = 8.075, z = 146.00`, pad widened to `x = ±14 mm`) |
| Middle | the **divider**, one piece 241.2 mm wide loaded from the front and bolted with 4 M3 screws across the seam onto integral stop pads |
| Front | the **cover**, 16 countersunk M3 screws (`x = -100, -25, 25, 55, 100` top/bottom) flanking both the body seam (0) and its own seam (40) while clearing the top-outer hinge barrel corner notches (`|x| >= 108`), with flush rebated overlap flanges closing the left USB-C bays and right M.2 pocket |

v1's under-board splice plate is gone; nothing lives under the board now,
because there is no "under". A second flat spine bar at the top was drawn and
then dropped - threading a 12 mm bar slot through the 8 x 9.65 mm top rail
left 1 mm walls against both the chamber and the cover rebate - and was
replaced by the two `Ø3.0 × 20 mm` alignment dowels (giving >= 3.2 mm walls
in the top rail and >= 2.4 mm walls in the widened centre-top divider stop
block).

### Print orientation

Body halves print **lying on their back**, rear face to the bed: 156 x 166 of
flat first layer, every internal feature opening upward, no support anywhere in
the shell. Cover and divider print flat; kickstand feet print lying on edge
(`8.0 x 67.6` bed footprint, `16.0 mm` tall) so the pivot bore is vertical;
`body_pwr_cap` prints upright on a brim and `body_pwr_retainer` prints flat
on its front face. All case parts print support-free.

Note this changes which way the layers run through the seam - they now stack
along Y, so a fastener through the seam would run **across** the layers rather
than along them. v1 ruled horizontal bolts out on exactly that grounds; the
objection does not transfer, and a cross-seam bolt is available if the three
ties ever prove insufficient.

---

# Screen

Modelled in [`src/screen.scad`](src/screen.scad). The panel is a `308 x 132 x
12.15 mm` slab (`~4.5 mm` corner radius, flush front glass) with a `130.5 x
100.25 x 11.34 mm` bump centred on the back (`23.49 mm` total panel depth,
`27.39 mm` outer screen shell).

- **Construction (Option A slide-together clamshell):** split on `x = 0` into
  `screen_left` (`+x`) and `screen_right` (`-x`) halves sliding onto the
  panel with `0.30 mm` XY slip (`scr_panel_r = 4.0`, `2.10 mm` perimeter
  walls) and `0.15 mm` axial relief (`1.35 mm` front lip) so tightening the rear
  screws never loads the glass. A bottom alignment boss (`x = ±14, z =
  34.05..48.50`, below the bump) carries **2× `Ø3.0 × 20 mm` steel dowels**
  (`Ø3.20` bores), paired with a hidden `4.0 mm` Y-step lap in the top bezel
  beam (`z = 166.65..168.75`). No closure magnets are needed.
- **Mounting:** four **M4 × 6 mm CSK** screws (`90°` countersinks flush in
  the `2.40 mm` rear wall, `3.60 mm` thread engagement into the panel's `5.0 mm`
  M4 holes on `75 × 60 mm` — separate from the Pi mount whose removable
  standoffs are removed flush). These pull the panel bump tight to the rear
  wall and tie both halves structurally across `x = 0`.
- **Hinge mounts (STEP-traced L/R symmetric):** `LCD_BRK` and `SUP_BRK` carry
  no L/R joggle, and `BASE_BRK` sits symmetrically at `y = 27.60` (`1.20 mm`
  inset). Stepped bosses inside the `11.34 mm` rear
  void outboard of the bump present Zone A (`y = 35.80`) and Zone B (`y =
  36.30`, `+0.50 mm` step) lands for three **`M3 × 6 mm`** screws per side into
  blind `Ø4.2 × 5.2 mm` M3 heat-set insert bores (`0.80 / 1.30 mm` closed rear
  skin), with three-zone barrel/shaft reliefs cleared across **0..125°** service
  swing (plus enclosed `y = 29.80..31.60` rear clearance pockets for the
  `BASE_BRK` M2.5 screw heads). Stepping the rear bump-depth shell down at `scr_rear_top_z = 158.0`
  clears the body rail cleanly to **125°**, while sloped shoulder risers
  across `|x| = [66.5, 108.0]` (`scr_shoulder_ramp_y0 = 36.40` to
  `y_scr_panel0 = 43.54`, `z = 158.0..168.75`) connect both shoulder roofs
  directly up into the top bezel without sacrificing the `125°` swing.
- **Bump top (open pocket):** an open `133.0 mm` pocket (`x = ±66.5, z =
  150.0..168.75`) framed by `2.40 mm` side cheeks leaves the entire top face of
  the bump unobstructed for OSD buttons, speaker grilles, and the `3.5 mm`
  headphone jack.
- **Finger pull notches:** two symmetric enclosed bottom-rear recesses
  (`|x| = 100..136 mm`, `36 × 8 mm` with `R4` top corners and an `R2.5` rounded
  bottom-front pull edge, `y = 29.80..41.14`) below the hinge columns let the
  user tilt the display when closed without loading the `x = 0` seam or touching
  the LCD panel (backed by a solid `2.40 mm` pull wall and leaving both center
  steel dowels and the front bezel intact).
- **USB-C (Option A crossing):** straight plug with a `Ø5.0 mm` round cable
  turns inside the `88.75 × 46.675 × 11.34 mm` left void (`x = +65.25, z =
  81.025`) and exits through a `10.5 × 14.0 mm` vertical slot in `screen_left`
  (`x = 110.5..121.0, z = 141.5..155.5`), aligned with `cover_left` and
  `divider` below the left hinge barrel (`z = 159.28`).

### Bezels and the front lip

Measured 7 mm top / left / right, 12 mm bottom, with flush front glass. User
powered-on verification confirmed the active pixels run right up to those
`7 / 7 / 12 / 7 mm` bezels:

| Source | Active area | Aspect |
|---|---|---|
| Confirmed bezel-implied bounds | 294.0 x 113.0 | 2.602 |
| From 12.3" at 8:3 spec | 292.5 x 109.7 | 2.667 |

Keeping `scr_lip` at **4 mm top/left/right and 6 mm bottom** (`300 x 122 mm`
aperture, R2 inner corners) preserves `3 mm` top/side and `6 mm` bottom margin
so print or assembly tolerance never covers pixels.

### Hinge holding torque

The hinge's job changed with the panel. Two cases:

- **Working** - the panel simply hangs. Its centroid is 13.7 mm forward of the
  axis, giving 0.120 N.m against 0.785 of hinge, **x6.55**. Nothing is being
  held up, and the panel holds itself closed without a latch.
- **Service** - swinging it clear sweeps through horizontal, which is the
  worst case and what the hinge is sized on.

The arm also shrank, because the axis is a knuckle-radius below the panel's
top edge rather than at its bottom: the centroid is 61.3 mm below the axis and
13.7 forward, so 62.8 mm rather than 68.4.

| Hinge kit | Holding torque | Service margin | Max screen |
|---|---|---|---|
| 3.3 kg-f/cm (original) | 0.647 N.m | x1.18 | 1.050 kg |
| 3.5 kg-f/cm (2nd gen) | 0.686 N.m | x1.25 | 1.113 kg |
| **4.0 kg-f/cm (heavy kit)** | **0.785 N.m** | **x1.43** | **1.273 kg** |

Panel **671 g** measured; screen total 0.891 kg, 0.549 N.m held horizontal.
**The 4.0 kg kit is confirmed in hand.** Note that all three kits pass here,
because the panel no longer swings on its full height.

---

# Design decisions (resolved)

### 1. Power button - modelled (top-right recessed)

The Framework power button lives on the input cover, which this build does not
use. Pin 44 (`SWITCH`) of the input cover connector is the power button line,
so a `6.0 x 6.0 x 5.0 mm` momentary tactile microswitch (`5.0 mm` includes
actuator; leads oriented fore-and-aft along Y) is mounted in the
top-right rail (`x = -65.0`, `y = 9.25`, `z = 168.75`, aligned in Y with the
top exhaust vents): a `Ø6.0 mm` printed cap (`body_pwr_cap.stl`, `Ø7.8 mm`
retaining brim `1.20 mm` thick, `3.15 mm` tall) slides in horizontally along the front-loading
`8.40 x 4.35 mm` cap channel (`+1.20 mm` vertical clearance above a `2.30 mm`-walled
`6.40 x 6.40 mm` switch pocket, leaving `5.20 mm` nominal / `5.45 mm` max vertical
switch space above the `z = 159.70` shelf) and lifts into a `Ø6.50 mm` bore with a
`1.0 mm x 45°` finger dish, sitting `0.70 mm` sub-flush while pressing the switch
against a `2.40 mm`-thick solid printed backstop shelf (`z = 159.70`) slotted
(`3.00 mm`) continuously into `board_cav`. A stepped front-loading retainer plug
(`body_pwr_retainer.stl`, tightened to `8.20 × 6.45 mm` body with four tapered
`±X` side friction ribs reaching `8.44 mm` and a top-front cap-side extraction
hook recess) slides along the `1.35 mm` top-flange floor ledges
above `pack_cav_z[1]` (`z = 158.35`), traps the switch body while clearing the
cap brim, and stays seated on its own while locking positively behind `cover_right` without glue or
modifications to `divider` or `cover_right`.

### 2. Cable routing - keyboard and display both done

**Keyboard: modelled.** Lower-left bay at `z 74.91` inside the front-open
left port pocket (`23.55 mm` past PCB, plus `20.55 mm` thinned board strip),
down into the open-top base trench (`x 103.5..130.5, y 2.40..78.89, z 3.10..13.55`,
with an inset upper flange notch `x 104.5..128.9` opening through `pack_cav` at
`y <= 28.8` so USB-C plugs can turn freely without weakening the bottom
`x = 100` cover screw, while leaving the front base wall `y 78.89..81.29`
completely sealed), and straight up into the left tray crossing (`y 58.19..78.89`,
outer tray face sealed) and open-top tray trough. Prints upward with zero overhang.

**Display: modelled (Option A).** Upper-left bay at `x +113.45, z 115.51`,
up the clear strip through `divider`'s open top-left corner notch
(`x 111.0..120.6, z 143.0..157.95`, `9.6 x 14.95 mm`), straight across
`cover_left`'s open-top U-notch (`9.5 mm` wide at `x 111.0..120.5, z 141.5..157.5`)
and `screen_left`'s vertical slot (`10.5 x 14.0 mm` at `x 110.5..121.0, z 141.5..155.5`)
just below
the left hinge barrel, and into the `88.75 x 46.675 x 11.34 mm` void beside
the bump to plug straight into the panel (`x +65.25, z 81.025`).

Bluetooth is not an escape for the keyboard: you cannot get into the BIOS
with it.

### 3. The display bracket's relief, and the 27.6 mm rail

**Resolved cleanly after fixing a STEP parser bug.** An earlier `0.E0`
scientific-notation regex bug in `tools/stp_cylinders.py` scrambled `(0,1,0)`
axes into `(0,0,1)` and misread `13_5_hinge_l_assy.stp`, producing a spurious
22.80 / 10.40 offset that pushed the vertical land down to `y = 7.00` (leaving
only a 7 mm web behind the inserts).

With `stp_cylinders.py` fixed and verified against both `13_5_hinge_l_assy.stp`
and `13_5_hinge_R_assy.stp` plus the dimensioned PDFs:

- `BASE_BRK` is a 1.0 mm flat plate in XZ (screw axis along **Y**, normal to
  the body's front face), **24.80 mm wide** (`2.70` outboard of hole 0, `2.60`
  inboard of hole 3), with a **6.00 mm** narrow rivet arm up the outboard edge.
- The bolt row sits **18.55 mm in-plane (-Z)** below the pivot axis (matching
  18.55 on the drawing) and **2.20 mm** behind the pivot in Y on both sides
  (`1.20 mm` inset into `body_t = 28.80`):

      land (pocket floor)   y = 29.80 - 2.20 = 27.60 (L/R symmetric)
      bolt row              z = 161.675 - 18.55 = 143.125

- Full 5 mm heat-set inserts sit in **27.6 mm of solid rail** (`22.6 mm` behind
  them), eliminating the 7 mm thin web entirely.
- The full hinge including the inboard knuckle barrel spans **45.80 mm** in X
  (`x [108.0, 154.6]`), so `body.scad` cuts a **three-zone stepped pocket**
  traced from the STEP (shallow flange shoulder recess, narrow rivet-arm
  relief stepped `0.3 mm` below the flange top to clear the joggle bend, and
  full `0..165.8 deg` barrel swing clearance) along with matching top-outer
  corner notches in `cover_plate()`.
- **Confirmed in hand:** on the physical 4.0 kg pair, both the left and right
  hinges match the `2.20 mm` inset (`hinge_axis_to_face_l = hinge_axis_to_face_r
  = 2.20`), whereas `13_5_hinge_l_assy.stp` showed `1.30` for the flat 3.3 kg
  left bracket.

**The keyboard changed hinge** - see below. The Framework bracket's 18.55 mm
vertical offset still puts a bottom-edge pivot under the desk, so a butt-form
torque hinge with its leaves in the plane of the knuckle lets the ledge-top
pad work cleanly.

On the display side, `LCD_BRK` + `SUP_BRK` carry three D3.30 holes on mirror-symmetric
stepped Zone A/B lands (now modelled in `src/screen.scad` with blind M3 heat-set
bores and barrel/shaft sweep reliefs to 125°).

### 4. The load path through the display hinge mount

Bolts strung out **parallel** to the hinge axis have no moment arm about it.
Hinge torque is reacted by the bracket bearing on the pad face and by the
bolts in shear, not by tension in the inserts.

The real laptop does exactly this, into a metal chassis. The stepped flange
pocket (`scr_flange`) now locates `BASE_BRK` against a printed shoulder
rather than relying on the bolts alone, and full 5 mm inserts sit in 27.6 mm
of solid rail on both sides. An embedded backing plate remains an option if
cyclic service swings fatigue plastic around the inserts.

### 4b. The keyboard's mount pattern - resolved

**The bottom case comes off.** That drops the keyboard 2 mm and exposes its
mounting holes, which settles retention: the tray **screws to the keyboard**
rather than gripping it. No gasket needed.

Factory screws are **KA2.0 x 6.0, head D3.5** - a 2 mm self-tapper, so 1.7
pilot and 2.5 clearance. Those numbers are what cracked it.

**The pattern: 10 holes**, from Keychron's aluminium-plate drawing. The DWGs
are binary AutoCAD and nothing here could read them until `dwg2dxf` went on
the machine; converted, they read like any other DXF.

| from left | from rear |
|---|---|
| 115.00, 191.00 | 6.00 |
| 20.00, 77.00, 229.00, 286.00 | 29.50 |
| 81.80, 214.80 | 86.50 |
| 286.00 | 96.00 |
| 25.11 | 98.50 |

**Established by cross-check, not by trusting one file.** Every one of the
plate's D1.70 x coordinates also appears in the bottom case's D1.70 set at
the same absolute value, so the two sources share an origin and the holes are
a real shared feature. The top case's 16 x D3.00 set - which looked like the
answer earlier - matched the bottom case at only **1 of 16**, and is
something else entirely.

The depth axis needed one inference: the plate drawing's y runs opposite to
the STEP files' z. It checks out on its own evidence. The two holes nearest
the rear edge land at x 115.0 and 191.0, which is **-38.12 and +37.88** about
the keyboard's centreline - a symmetric pair 6 mm in from the back, exactly
what flanks a centred USB-C port. That confirms the sign and independently
agrees with the measured port position.

**In the tray: posts.** The screws come DOWN through the keyboard - its plate
is already countersunk for them - and thread into posts standing up off the
tray floor, exactly as the removed bottom case's bosses did. An earlier pass
had this backwards, as clearance holes and counterbores on the assumption the
screws ran up from underneath; that would have left them nothing to bite.

The posts also mean the keyboard **stands off the floor** rather than resting
on it, which is what you want once the bottom case is gone: the PCB's solder
side and whatever hangs below it get clearance instead of bearing on plastic.

**The posts are all different heights**, because the keyboard's underside is
stepped (`4.1 mm` OD). Measured and test-fit tuned (`+2.60 mm` on rows 2–4), back to front:

| from rear | posts | height |
|---|---|---|
| 6.00 | 2 (flanking the USB-C) | **10.40** |
| 29.50 | 4 | **10.25** |
| 86.50 | 2 | **7.91** |
| 96.00 / 98.50 | 2 | **7.60** |

That 2 / 4 / 2 / 2 grouping falls straight out of the extracted pattern when
sorted by distance from the rear, and the pair of 10.4s is the pair flanking
the centred USB-C port. Third independent confirmation that the pattern and
the rear-edge call are both right.

It is not a slope to model: the gradient runs 0.117 / 0.041 / 0.033 per mm
back to front, so the underside is stepped rather than one tilted plane.
Per-post facts, stored as a third component in `kbd_mount_xz`.

**And the standoff does not add to the tray.** Both 20.7 and 4.65 are
referenced to the desk - the surface the keyboard rests on, which is the
tray floor - so the standoff is already inside them. An earlier pass added a
post height on top of both and inflated the package by 3 mm for nothing.

### 4a. The keyboard hinge, and where the tray pivots

**TAODAN 360-degree friction torque hinge, 0.3 N.m each, measured.** A pair
gives `0.600 N.m` against the keyboard leaf's `0.408 N.m` — **`×1.47`**, where a
second Framework kit would have been oversized.

| | |
|---|---|
| leaf from the axis | 24.0 long, 6.45 wide, 1.5 thick |
| closed leaf gap | **4.15 mm** between facing leaf surfaces when closed parallel (`±2.075 mm` from axis; outer seating face at `3.575 mm`) |
| knuckle OD | 7.6 - half the Framework's 14.15 |
| holes | 2 x M3, at 4 and 14 from the external leaf edge |
| ... from the axis | **10 and 20**, pitch 10 |

Two holes along the leaf's length means **the bolt line runs perpendicular
to the axis** - the opposite of the Framework bracket, which is why this gets
its own mount rather than a re-cut of that one.

**It also forced the tray's pivot to move.** With the axis at the tray's
mid-thickness, the tray's inboard corners sweep a disc of its half-thickness
— `11.55 mm` — straight through the ledge, and the relief that needs swallows
the inner bolt hole at `10 mm` whole, by `4.05 mm`. The relief is tray-driven, so
it only shrinks if the tray stops pivoting about its middle.

Pivoting on the tray's **front-bottom edge** sends the whole sweep up and
back instead of down into the ledge. The only relief left is for the knuckle,
`4.20` instead of `11.95`, and both holes land on solid ledge with `3.70` to spare.

It costs rake: the tray lands on the axis height rather than half a thickness
below it, so it tips **`5.01°` (`95.01°` swing, `~6.36°` with the K3's own `2.75 mm` if sloped forward)**. Still a normal keyboard angle, and the cheapest of the ways out.

Because the closed hinge leaves sit `4.15 mm` apart (`±2.075 mm` from the pivot axis to their facing faces), both the base leaf (ledge top) and moving leaf (`kbd_tray` bottom face) sit in **3.575 mm recesses** (`2.075 mm` half-gap + `1.5 mm` leaf thickness) so the folded tray can still sit flat on the ledge, and the cable routes internally from the open-top base trench (`y 2.40..78.89`) straight up into `tray_left`'s bottom crossing (`y 58.19..78.89`), keeping the front faces of both base and tray completely sealed.

**The 18 mm is along the axis, not across it** - two 7 mm leaves side by side
so they can pass each other through 360 degrees. The two leaves therefore do
not share a centreline, so the base leaf's holes sit off the hinge's centre
and the bores have to follow.

The measurements close exactly:

    2.5 + 6.45 + 0.1 + 6.45 + 2.5 = 18.00

Four numbers taken separately summing to the fifth to 0.00 is a strong check
that none of them is wrong - the same reasoning that validated the bolt
pattern against two independently drawn sheets. An earlier pass had the
leaves at 7.0 and the set overshot by a millimetre; the 0.1 gap and the true
6.45 account for it.

Bores are referenced from the hinge's **end** rather than its centre, since
that is what the 2.5 was measured from:

    leaf near edge    2.5 from the end
    leaf centre       2.5 + 6.45/2 = 5.725 from the end
    hinge at x        132 .. 150, bores at x +/-144.275

An M3 screw in a 3.2 clearance hole has 0.2 mm of slop, so this is a position
that has to be right - the 0.275 correction from the 7.0 assumption is inside
that budget but not by much.

Which end takes the base leaf is free by symmetry - the L and R hinges are a
mirrored pair, so swapping left and right flips the leaf handedness at both
stations at once and the mount stays symmetric either way.

### 5. Hinge fastener retention - heat-set inserts modelled

Four fasteners each across a `19.5 mm` span carry hinge torque every time the
panel swings for service. All hinge mounts therefore use **brass heat-set
inserts** rather than tapping directly into plastic: `M2.5 × 5 mm` (`BASE_BRK`
in `27.6 mm` solid body rails behind the stepped `scr_flange` locating
shoulder) and `M3 × 5 mm` (`LCD_BRK` in blind screen bosses and TAODAN
keyboard hinges). An embedded metal backing plate remains an optional upgrade if
heavy cyclic service swings fatigue plastic around the body inserts.

### 6. The bay openings and the fan duct

Both the exhaust duct and the right-hand bay cutouts are now modelled:

- **The right-hand bays.** The left pair is settled as internal and needs no
  cutout. The right pair keeps two inboard card guides (`30.8 x 9.25 mm`,
  including `+1.80 mm` rearward relief toward the back of the case for taller
  cards like the Ethernet module, separated by a `9.8 mm` guide web) with **4 tapered alignment rails**
  (`|x| = 122.0..144.5`, `1.00 mm` protrusion / `28.80 mm` tip-to-tip at
  `y = 11.385..12.605` with `45°` support-free lower bevel and `1.50 mm` X
  lead-in ramps retaining cards in Y), **rear-open bay windows** (`x [-146.92, -129.00]`,
  `y [0, 6.435]`, `r = 3.0 mm` inboard corners) with **middle-half inboard finger-grip
  extensions** (`15.40 mm` centered in Z extending to `x = -115.92`, `r = 4.0 mm` corners,
  flush with the inner end of each `32 mm` card while leaving `13.92 mm`
  to the intake vents at `x = -102.0`), and a `12 mm` inboard cradle (`x [-129.00, -117.00]`)
  — keeping the top and bottom quarters of `board_cav`'s rear plenum wall and cradle closed from behind — opening into
  **one connected rear-open outer step** (flat shelf `z [57.86, 132.56]`,
  `y [0, 20.00]`; outer lip `z [54.86, 135.56]`, `outer_lip_y1 = 23.00`,
  `6.0 mm` outer corner radius), swept continuously around the top, front-beam,
  and bottom edges (`r_in = 1.5 mm` inner concave, `r_out = 3.0 mm` outer
  convex, `1.0 mm` proud card lip), carried straight through the rear face
  while keeping the **`8.8 mm` front rail beam** (`5.80 mm` outer flat face,
  `13.1 mm` front rail backing in front of the bay guides; `4.37 mm` below the
  display hinge flange and `2.37 mm` clear of the front-open rounded `26.5 mm`
  M.2 WiFi pocket (`r = 2.5 mm`, hidden behind the closed screen, providing
  direct front access to the M2 boss and U.FL snaps)).
- **Exhaust ducting.** Integral baffle walls (`x [19.8, 22.2]` and `[91.0, 93.4]`)
  and a rear-plenum recirculation blocker (`z 144.99..147.39, y <= 8.70`,
  `1.50 mm` clear of the real `z 143.49` exhaust shroud) now
  channel exhaust air from the three outlets straight through six matched top
  slots. Intake air still shares the full rear plenum.

### 7. The depth stack has no estimates left in it

Closed. `mb_thick` came off the drawing and the bare PCB came off calipers at
**1.1 mm**, so every term from the rear wall to the front cover is now either
measured or from Framework's CAD. That was the last guess in the depth
direction.

---

# Material notes: PETG prototype to engineering-plastic final

### Shrinkage is the thing that will bite

Over a 310 mm part, ABS at ~0.7% shrinks **2.2 mm** - an order of magnitude
more than any clearance in `params.scad`. A model that fits perfectly in PETG
will not fit in ABS. Set `shrink_xy` per material and `apply_shrink = true`
applies `shrink_scale` across the printable bed-XY axes of all printable
exports (`body`, `cover`, `divider`, `kickstand`, `pwr_cap`, `pwr_retainer`, `kbd_tray`, `screen`, `coupon_hinge`)
while keeping `whole`, `assembly`, and `check_clash` nominal:

| Material | `shrink_xy` |
|---|---|
| PETG | 0.002 |
| ASA | 0.006 |
| ABS | 0.007 |
| PC | 0.007 |
| PA-CF | 0.003 |

PA-CF shrinks least of the engineering options, because the carbon fill
restrains it - a real argument for it beyond stiffness.

### Print test coupons, not full parts

Do not validate a material by printing a 156 mm shell half. Model small coupons
- one hinge mount, one rail corner - and print those in the final material
first. A failed coupon costs 20 minutes; a failed shell half costs most of a
day.

### Per-material, on this printer

**ASA over ABS.** Same mechanical class, better UV stability, noticeably less
warp, less odour in a chamber. Both need the U1's seal cover; chamber 50-60 C.

**PC** wants a 110-120 C bed and the U1 caps at 100. Expect an adhesion
promoter and a brim, and it needs to print *from* a dryer.

**PA-CF** is the strongest choice and the best at resisting hinge torque, but:
it needs an active dryer, and **carbon fill will destroy the stock stainless
nozzle**. Budget for hardened steel or ruby, and consider 0.6 mm.

**Annealing** PC or PA-CF gains real strength but causes further shrinkage and
distortion. Never anneal a part after fitting it.

### Splitting helps warp

~156 mm halves warp far less than a 313 mm monolith would. The split forced by
bed size is also the best thing for dimensional stability in ABS/ASA. The v2
halves are a better print than v1's too: a flat 156 x 166 footprint lying on
its back, against v1's 156 x 228 tray.

### Use the toolchanger

All 12 case parts print support-free in their stated orientations, so the
toolchanger is primarily useful for optional co-printed TPU feet on the base
ledge underside and kickstand tips.

---

# Building

    openscad -D 'part="left"'        -o build/body_left.stl        src/body.scad
    openscad -D 'part="right"'       -o build/body_right.stl       src/body.scad
    openscad -D 'part="cover_left"'  -o build/body_cover_left.stl  src/body.scad
    openscad -D 'part="cover_right"' -o build/body_cover_right.stl src/body.scad
    openscad -D 'part="divider"'      -o build/body_divider.stl      src/body.scad
    openscad -D 'part="kickstand"'    -o build/body_kickstand.stl    src/body.scad
    openscad -D 'part="pwr_cap"'      -o build/body_pwr_cap.stl      src/body.scad
    openscad -D 'part="pwr_retainer"' -o build/body_pwr_retainer.stl src/body.scad
    openscad -D 'part="left"'        -o build/tray_left.stl        src/kbd_tray.scad
    openscad -D 'part="right"'       -o build/tray_right.stl       src/kbd_tray.scad
    openscad -D 'part="left"'        -o build/screen_left.stl      src/screen.scad
    openscad -D 'part="right"'       -o build/screen_right.stl     src/screen.scad

`part="whole"` is the default and is for looking at. `part="assembly"` adds
the real screen housing and keyboard tray over a desk plane, which is how the
folding and service-swing geometry gets checked rather than assumed; `-D
scr_a=90` swings the display up on its service hinge (`0..125 deg` clear).

![Body](build/body_front_iso.png)
![Screen rear](build/screen_rear_iso.png)
![Screen front](build/screen_front_iso.png)

## Assembly order

It only goes together one way, which is a good sign:

1. Join the two body halves on the bottom steel spine bar and the `2×` top `Ø3.0 × 20 mm` steel dowel pins (top cover rail + centre divider stop block).
2. Press the 4 `Ø5.95 × 1.75 mm` magnets into the body slot ceilings and
   kickstand feet (checking opposing/attracting polarity on each side before
   seating), then place the feet into the underside slots and slide the steel
   pivot pins through from inside the board chamber into the blind outboard
   pockets.
3. Board onto the standoffs (and WiFi card onto its M2 boss); plug display and
   keyboard USB-C cables into the left bays (keyboard cable drops through the
   open-top base trench).
4. Front-loaded divider slips over the display cable at its top-left corner
   notch and bolts onto the 4 stop pads with countersunk M3 screws; route the
   battery cable through the divider slot to `BATTERY CONN`.
5. Pack seats in the divider's cradle rails.
6. Slip `cover_left`'s open-top U-notch over the display USB-C cable (no
   unplugging required to remove or install) and bolt `cover_left` onto the
   flange. On the top-right (`body_right`), drop
   `body_pwr_cap.stl` up through the top bore, slide in the wired
   `6 x 6 x 5 mm` switch with its two Y-aligned leads passing down through the
   continuous backstop/flange slot into `board_cav`, slide `body_pwr_retainer.stl` in front of it, and
   bolt `cover_right` onto the flange with countersunk M3 screws.
7. Bolt the keyboard hinges to the ledge and tray.
8. Seat `Ø4.2 x 5 mm` M3 heat-set inserts into `screen_left` and
   `screen_right` and bolt `LCD_BRK` to each half with 3× `M3 x 6 mm` screws;
   feed the display USB-C plug through `screen_left`'s rear slot and plug it
   straight into the panel; insert 2× `Ø3.0 x 20 mm` steel dowels in the
   bottom alignment boss, slide the screen halves onto the panel engaging the
   hidden top bezel Y-lap, fasten the 4× `M4 x 6 mm` CSK rear screws, and
   swing open ~90° to bolt `BASE_BRK` onto the body rail lands.

## Tools

`tools/dxf_circles.py` extracts hole centres and diameters from a DXF. This is
what produced the hinge bolt pattern, after a raster reading off the PDF turned
out to be wrong - and then the mainboard datum, the fan circle and the
expansion connectors.

`tools/dxf_views.py` clusters a sheet's geometry into views and finds
axis-aligned rectangles in one. A bolt pattern is circles; an exhaust outlet
is a rectangle, and it lives on a sheet that also carries dimensions, leaders,
hatching and a title block. Reading the PDF pages as images is the fast way to
see *what* a sheet contains; this is how you get a number off it you can
trust.

`tools/stl_bbox.py` prints bounding box and volume - a cheap check that an
export is the size you expected.

Keychron's two DWGs are binary AutoCAD (AC1015). `dwg2dxf` from LibreDWG
converts them - note the argument order is `dwg2dxf IN -y -v2000 OUT`, and
it silently prints usage rather than erroring if you get it wrong. Output
lands in `reference/Keychron-K3-Official-CAD-3D/converted/`.

`tools/stp_cylinders.py` pulls cylinders and circles out of a STEP file with
their axes, resolving `AXIS2_PLACEMENT_3D` references by hand - no STEP
library. A bolt pattern is circles and a pivot is a cylinder, so between them
that is most of a hinge. It groups features by `MANIFOLD_SOLID_BREP` so
component frames in an assembly are not accidentally mixed, using `VERTEX_POINT`
extents for solid bounding boxes and STEP-safe `0.E0` scientific-notation
parsing (fixing an earlier regex split that scrambled `(0,1,0)` axes into
`(0,0,1)`).

`tools/stl_shells.py` splits an STL into connected shells and reports each
one's signed volume. OpenSCAD's render summary gives a "Volumes" count but not
where they are, and a count above 2 means either a detached lump or a sealed
cavity. It immediately earned its keep: every mainboard standoff was rendering
as a **loose cylinder rattling around inside a hollow shell**, because a boss
starting exactly flush with the cavity face is a coincident-face union that
CGAL resolves as touching-but-separate. The STL was still "simple", so nothing
else complained. v1 had the same latent bug. The bosses now root 0.6 mm into
the wall, and both halves come out as one shell.

---

# Status

Modelled: the hinge fit gauge, the keyboard tray (flush `312.80 mm` width with
square open-pose rear corners, extended `r = 6.0` base front-edge fillets,
10 stepped mount posts, open-top left-only cable trough, and sealed outer face),
the slide-together screen housing
(`screen_left` / `screen_right` with 4× M4 CSK panel mounts, bottom `Ø3.0`
dowel boss, symmetric bottom-rear finger pull notches, symmetric enclosed rear
`BASE_BRK` M2.5 screw-head clearance pockets, hidden top bezel Y-lap, open bump-top pocket, sloped shoulder risers connecting both shoulder roofs to the top bezel, stepped STEP-traced
screen-side hinge bosses/reliefs, and Option A display USB-C crossing slot),
and the v2 body - shell, intake plenum and standoffs (with flat-topped M2
WiFi boss and axis-corrected M.2 pocket), open mainboard/pack chambers,
front-bolted divider (with battery cable slot at `x [67, 111]`, `9.6 × 14.95 mm`
top-left display cable notch, and segmented cradle rails clearing the bottom ear,
cable, and four top tabs), staggered 16-screw cover (with barrel corner notches
and open-top left display USB-C notch), top-right recessed power button (`body_pwr_cap`,
`body_pwr_retainer`, and `body_right` pocket/backstop), stepped STEP-traced
display hinge pockets, right-hand connected rear-open expansion bays with
inboard support cradle, keyboard hinge mounts, 8 mm kickstand with inboard pin
insertion, Gridfinity magnet retention, and finger pull notches/grab lips,
exhaust duct and matched top grille, open-top keyboard cable trench with sealed
front wall, split, top-seam `Ø3.0` dowel pins, and spine bars. All **13 printable STLs** (12 case parts +
`coupon_hinge`) are manifold, single-shell, fit the 270 mm bed, and apply
`shrink_scale`.

The mainboard, battery, hinge, and keyboard CAD references have been read.

Next: the PETG test build has been printed, assembled, and verified working;
next is load thermal testing and an optional shrinkage coupon before printing
the final enclosure in engineering plastic (ASA or PA-CF).

### Hinge bolt pattern

Extracted from the DXF vectors with `tools/dxf_circles.py` rather than read off
the PDF, after an initial raster reading of "3 holes at 18.55 mm pitch" turned
out to be wrong - those 18.55 dimensions run along the hinge axis.

The bracket view measures 22.80 x 23.35 mm, agreeing with the drawing's 22.85,
and carries one row of four holes:

| | | | | |
|---|---|---|---|---|
| x from first hole | 0.000 | 5.500 | 14.000 | 19.500 |
| diameter | 2.60 | 2.70 | 2.70 | 2.60 |
| | | | *slot* | |

Symmetric at 5.5 / 8.5 / 5.5, not evenly pitched. The third feature is a
**slot, not a hole** - two Ø2.70 arcs 0.4 mm apart sharing tangent lines, which
is how a slotted hole is drawn. It absorbs tolerance, so the printed mount must
not pin it.

**Cross-checked against the right-hand hinge**, which mirrors it exactly: same
19.500 span, same 22.80 x 23.35 view, pitches reversed. Two independently drawn
parts agreeing to three decimal places is strong evidence the extraction is
right.

Confirmed against the STEP files, physical 4.0 kg hinge kit, and printed
coupon: `BASE_BRK` stands vertically at the front face with this 4-feature row
running along X at `scr_land_z = 140.125`, 18.55 mm below the pivot axis, and
both L and R lands sit symmetrically at `scr_land_y = 27.60` (`1.20 mm` inset
into `body_t = 28.80`, matching the physical 4.0 kg kit).

## Coupons

`src/coupon_hinge.scad` - hinge bolt-pattern fit gauge. Three rows of four pins
on the pattern above, at 0.30 / 0.20 / 0.10 mm undersize (rows A / B / C).
Print flat, pins up, no supports, ~15 minutes. Two notches on the front edge
are exactly `hinge_base_span` (19.500 mm) apart, so calipers across them check
XY scale independently of whether the bracket fits.

**Result (Snapmaker U1, PETG):** row **C (`0.10 mm`)** gives the best fit;
rows A (`0.30 mm`) and B (`0.20 mm`) are loose. `clr_snug` is calibrated to
**`0.10`** in `src/params.scad`.

    openscad -o build/coupon_hinge.stl src/coupon_hinge.scad

## Prototype validation & optional refinements

| Item | Why it matters |
|---|---|
| **Heat-set insert outer knurl ODs** | Verify purchased `M2.5 × 5` and `M3 × 5` inserts against the modeled `Ø3.5 / Ø3.6` and `Ø4.2` bores in `src/params.scad` before final print. |
| **Keyboard rake direction (`kbd_rake`)** | Non-structural (`kbd_h_max = 20.7` sets the pocket and rim); measuring keycap height at both ends with the case off settles only the estimated typing angle (`~6.46°` vs `~3.76°`). |
| **Thermal testing / optional intake shroud** | Rear intake plenum is intentionally open; add a fan intake shroud only if measured load thermals show recirculation inside the lower plenum. |
| **Final material shrinkage coupon** | Re-run `coupon_hinge.stl` with `shrink_xy` updated from PETG (`0.002`) before printing the full enclosure in ASA (`0.006`) or PA-CF (`0.003`). |

---

## License

This project's case design, OpenSCAD sources, tooling scripts, generated models,
and documentation are licensed under the **Creative Commons
Attribution-NonCommercial-ShareAlike 4.0 International** license
([CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/); see
[LICENSE](LICENSE)).

Third-party hardware reference files documented in
[reference/README.md](reference/README.md) are excluded from this repository
and remain under their respective upstream licenses.
