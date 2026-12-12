#####################################################
# VMD (text mode), run from the Sphere/ folder:
# cut a sphere of EXACTLY Nw water molecules out of the equilibrated water box (the Nw molecules closest to the centre)
# Writes sphere.psf and sphere.pdb, centred on the origin
#####################################################
set psf  "../Solvate/waterbox90.psf"
set coor "../NPT/NPT.restart.coor"
set xsc  "../NPT/NPT.restart.xsc"
set Nw   5680        ;# number of water molecules in the sphere

# box edge: second number on the last line of the xsc file (step a_x a_y a_z b_x ...)
set fh [open $xsc r]
set last ""
while {[gets $fh line] >= 0} {
    if {[string index $line 0] ne "#" && [string trim $line] ne ""} { set last $line }
}
close $fh
set box [lindex $last 1]
puts "box edge from xsc: $box A"

mol new $psf type psf waitfor all
mol addfile $coor type namdbin waitfor all

# put every molecule back inside the cell (whole molecules), box centred on the origin
pbc set [list $box $box $box] -all
pbc wrap -compound residue -center origin

# squared distance of every water oxygen from the centre
set ox [atomselect top "name OH2"]
set nwat [$ox num]
puts "waters in the box: $nwat"
if {$nwat < $Nw + 100} {
    puts "ERROR: the box holds too few waters for a sphere of $Nw"
    quit
}
set L {}
foreach p [$ox get {x y z}] {
    foreach {x y z} $p {}
    lappend L [expr {$x*$x + $y*$y + $z*$z}]
}
set L [lsort -real $L]
set r2cut [expr {([lindex $L [expr {$Nw-1}]] + [lindex $L $Nw]) / 2.0}]
set Rcut [expr {sqrt($r2cut)}]
puts "sphere radius = $Rcut A   (box half-width = [expr {$box/2.0}] A)"
if {$Rcut > [expr {$box/2.0 - 2.0}]} {
    puts "ERROR: the sphere does not fit in the box - use a bigger water box (edit Solvate/build_box.tcl and Minimization.conf)"
    quit
}

set sel [atomselect top "same residue as (name OH2 and (x*x + y*y + z*z) < $r2cut)"]
set nmol [llength [lsort -unique [$sel get residue]]]
puts "molecules kept: $nmol   (wanted $Nw)   atoms: [$sel num]"

$sel moveby [vecscale -1.0 [measure center $sel weight mass]]
$sel writepsf sphere.psf
$sel writepdb sphere.pdb
puts "wrote sphere.psf and sphere.pdb"
