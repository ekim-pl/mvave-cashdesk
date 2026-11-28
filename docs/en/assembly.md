# Fit and assemble the dock

[Polski](../pl/assembly.md)

![Cashdesk with an SMC‑PAD in the lower tray and an FM‑1 in the rear tray](../../assets/assembly.png)

[SMC‑Mixer assembly](../../assets/assembly-mixer.png) · [Rear port access](../../assets/rear-access.png)

## Measure the devices

Both devices stay in their factory housings. Measure height from the surfaces that rest on the four supports, including the feet where applicable, to the flat control face. The model uses the following starting dimensions:

| Device | Housing width × depth | Default support-to-panel height | Published overall height |
|---|---:|---:|---:|
| FM‑1 | 161.5 × 96.5 mm | 22 mm | 28.6 mm |
| SMC‑PAD | 227 × 147 mm | 26 mm | 38 mm |
| SMC‑Mixer | 256 × 122 mm | 26 mm | 40 mm |

Manufacturer specifications: [FM‑1](https://www.m-vave.com/product?id=fm-1), [SMC‑PAD](https://www.m-vave.com/product?id=smc-pad), [SMC‑Mixer](https://www.m-vave.com/product?id=smc-mixer).

Measure your unit before printing an overlay. The model uses corner radii of 9 mm for the FM‑1, 10 mm for the SMC‑PAD and 4 mm for the SMC‑Mixer. The SMC‑PAD layout follows the [eight-knob manual drawing](https://manualf.oss-cn-hongkong.aliyuncs.com/manual/MIDI-KEYBOARD/SMC-PAD_ZE.pdf), scaled to the published footprint. Its feet and corner radius are estimated from [Sinco’s FCC photos](https://fccid.io/2ARCP-SMC-PAD/External-Photos/External-photos-7060343). The FM‑1 layout follows the fm1-case360 reference. The SMC‑Mixer control locations are approximate.

## Prepare the parts

Each configuration produces eight printable STL files:

- A lower tray and frame named `pad-tray.stl` and `pad-bezel.stl`, or `mixer-tray.stl` and `mixer-bezel.stl`.
- An FM‑1 tray and frame named `fm1-tray.stl` and `fm1-bezel.stl`.
- `gutter-cover.stl` with two outer cable lids, and `seam-bridges.stl` with four snap bridges.
- `fit-inserts.stl` with three sizes of rigid locator inserts, 16 of each size, and `height-shims.stl` with 16 round shims across both frame styles.

The trays, frames and lids export flat at Z=0. Print the frames face down with the clips pointing up. The SMC‑PAD tray pair measures 248 × 189 mm at the front and 248 × 117.88 mm at the rear in print orientation. The SMC‑Mixer lower tray needs 277 mm of printable width. Preview supports under the front tray’s dovetail keys, which begin 3.2 mm above the build plate, and at the cable openings. Clean the flat key bottoms before joining the trays.

Check the printed bridge latch, device fit and plug clearance before committing to a full build. The FM‑1’s 70 mm rear window provides access to audio, MIDI IN, USB‑C and the power switch. Confirm your plugs seat fully and the switch is reachable with the frame fitted.

## Assemble the dock

1. **Join the trays.** Lower the front tray vertically into the four rear dovetail channels. Set both trays flat and push one snap bridge into each pair of reinforced slots from above until the rear tongue clicks. To separate the trays, remove the frames, press each tongue inward through its access notch and lift out the bridge.
2. **Fit the inserts.** Each tray has eight locator posts, two per edge. Deburr the insert contact faces, then start with the smallest inserts. The three sizes leave about 0.45, 0.25 and 0.10 mm of nominal play per side with the default clearance. Use the closest fit that still lets you seat and remove each device.
3. **Set the height.** Use the first two rows of shims for control overlays or the last two rows for flush open frames. In each pair, the first row is for the lower controller and the second for the FM‑1. For the SMC‑PAD, place the two taller shims under the rear feet and turn the high side of all four shims toward the rear.
4. **Route cables and fit the frames.** For flush open frames, snap in the frames before sliding the devices into their pockets along the slope. For control overlays, seat the devices first and clip the bezels over the controls. To remove an overlay, release its clips in stages through the top slots with a narrow flat tool. To remove an open frame, lift the device out first and release the clips through the opening.
5. **Close the cable gutter.** Press each of the two outer lids into its recessed seat until both clips engage. The center section is integrated into the frame. Lift a lid from its inner notch to remove it.

## Finish and customize

The default dock tilts the front tray 7° and the FM‑1 tray 15°. Their upper edges meet at the same height at the seam, including when you adjust the tilt. The trays have 3.2 mm floors and nominal 3.2 mm shell walls, with reinforcement near the dovetails. The opening between the two side webs is 104 mm on the SMC‑PAD case and 133 mm on the SMC‑Mixer case.

For the reference finish, use charcoal below Z=7 mm on each tray, cream above it and amber in the top accent groove. **Top accent groove** controls the width and depth on both frames. The defaults are 1.5 mm wide and 1 mm deep. The groove becomes shallower above the FM‑1 port window to keep material in the frame bridge. Set the colors under **Case colors** for the preview, configured OpenSCAD assembly and multicolor 3MF. For single-color parts, fill the open groove with paint after printing.
