# Reference Material

Third-party CAD models, 2D drawings, and locally rasterized reference renders live under `reference/` locally and are **ignored by git** (`.gitignore` excludes `/reference/*` except this `README.md`).

> **Note:** `src/*.scad` is completely self-contained. None of the files in `reference/` are required to build the printable STLs or run clash checks.

---

## 1. `reference/Framework-Laptop-13/`

- **Upstream:** <https://github.com/FrameworkComputer/Framework-Laptop-13>
- **License:** CC BY 4.0 (Framework Computer Inc.)
- **Referenced commit:** `9680262347b80efe2314673bf1f26eb955165fca` (`Add STP file of webcam`)
- **Fetch command:**

```bash
git clone --depth 1 https://github.com/FrameworkComputer/Framework-Laptop-13.git reference/Framework-Laptop-13
```

### Files referenced by this project
- `Mainboard/OpenSCAD/tray.scad` — mounting standoff datum coordinates
- `Mainboard/2D/fw_main_pcb_generic_2_w_fan_{1..4}.dxf`, `Mainboard/2D/fw_main_pcb_generic_2_w_fan.pdf` — board envelope, component heights, fan circle/cutout, exhaust outlets, expansion bay coordinates, and `BATTERY CONN` coordinates
- `Battery/fw_13_5inch_battery.pdf`, `Battery/fw_13_5inch_battery.dxf`, `Battery/FWKNAQ9_G01_20210911.stp` — 55 Wh battery envelope, retention tabs, bottom-centre mounting ear, and cable exit location
- `Hinges/13_5_hinge_l_assy.stp`, `Hinges/13_5_hinge_R_assy.stp`, `Hinges/13_5_hinge_{l,r}_assy_{1,2}.dxf`, `Hinges/13_5_hinge_l_assy_00.pdf`, `Hinges/13_5_hinge_R_assy_00.pdf` — `BASE_BRK` 4-hole bolt pattern, stepped barrel/arm reliefs, and `LCD_BRK` 3-hole screen mount geometry

---

## 2. `reference/ExpansionCards/`

- **Upstream:** <https://github.com/FrameworkComputer/ExpansionCards>
- **License:** CC BY 4.0 (Framework Computer LLC)
- **Fetch / source directories:** Copy `Mechanical/OpenSCAD/` and `Mechanical/Drawing/` from the upstream repository into `reference/ExpansionCards/` (shallow-cloning into a temporary directory if desired).

### Files referenced by this project
- `ExpansionCard.scad`, `ExpansionCard.stl` — outer card envelope (`30.00 × 32.00 × 6.80 mm`) and Y-alignment rail profile
- `ExpansionCard_Retrofit.pdf`, `ExpansionCard_Retrofit.dxf`, `ExpansionCard_Retrofit_Outline.dxf` — exposed USB-C neck reach (`2.47 mm`) and connector centering

---

## 3. `reference/Keychron-K3-Official-CAD-3D/`

- **Source:** Official Keychron K3 V2 3D/2D CAD package (see also <https://github.com/Keychron/Keychron-Keyboards-Hardware-Design>)
- **License:** Source-available for personal use, education, and compatible accessory/case design (per Keychron CAD release terms)

### Files in package & DXF conversion
- `K3-US:UK:JP-Aluminum-Plate-20221025.dwg`
- `K3-US-PCB-20220926.dwg`
- `K3_US_Bottom_Case.stp`
- `K3_US_Top_Case.stp`
- `K3-US-Full-Model.stp`

The binary AutoCAD DWGs (AC1015) were converted to DXF with LibreDWG's `dwg2dxf` into `reference/Keychron-K3-Official-CAD-3D/converted/` (`K3-US_UK_JP-Aluminum-Plate-20221025.dxf` and `K3-US-PCB-20220926.dxf`) to cross-check the 10-screw bottom-mount pattern:

```bash
mkdir -p reference/Keychron-K3-Official-CAD-3D/converted
dwg2dxf "reference/Keychron-K3-Official-CAD-3D/K3-US:UK:JP-Aluminum-Plate-20221025.dwg" -y -v2000 reference/Keychron-K3-Official-CAD-3D/converted/K3-US_UK_JP-Aluminum-Plate-20221025.dxf
dwg2dxf "reference/Keychron-K3-Official-CAD-3D/K3-US-PCB-20220926.dwg" -y -v2000 reference/Keychron-K3-Official-CAD-3D/converted/K3-US-PCB-20220926.dxf
```

---

## 4. `reference/renders/`

Locally rasterized PNG images generated from Framework PDF drawings for visual inspection (`pdftoppm -png -r 200`):
- `battery-1.png` (from `fw_13_5inch_battery.pdf`)
- `hinge_l-1.png`, `hinge_l-2.png` (from `13_5_hinge_l_assy_00.pdf`)
- `hinge_base_detail-2.png` (zoomed crop of the `BASE_BRK` hinge detail)
