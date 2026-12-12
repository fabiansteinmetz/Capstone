# VMD (text mode), run from the Solvate/ folder: a 90 A cube of TIP3P water made with the Solvate plugin.
# Writes waterbox90.psf and waterbox90.pdb (box centred on the origin, like solvate.tcl for NMP).
package require solvate
solvate -minmax {{-45 -45 -45} {45 45 45}} -o waterbox90
