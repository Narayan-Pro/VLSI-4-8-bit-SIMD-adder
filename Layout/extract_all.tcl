set cells {INV TG GEN TGXOR NOR2G CPLXOR DFF_TG DOMC1 DOMC2 DOMC3 DOMC4
           CLA4_TOP CLA4REG_TOP SIMD8_TOP BASE8_TOP}

file mkdir netlists/ext_files
set rpt [open netlists/drc_report.txt w]
puts $rpt "Layout          DRC errors"

foreach c $cells {
    load $c
    select top cell
    expand

    drc check
    drc catchup
    set n [drc list count total]
    puts $rpt [format "%-15s %s" $c $n]

    if {[string match *_TOP $c]} { port makeall }

    extract path netlists/ext_files
    extract all

    ext2spice lvs
    ext2spice hierarchy off
    ext2spice format ngspice
    ext2spice scale off
    ext2spice cthresh 0
    ext2spice subcircuit top on
    ext2spice -p netlists/ext_files -o netlists/$c.spice
    exec sed -i -e {/^\*/d} -e {s/ *;.*$//} -e {/./,$!d} netlists/$c.spice
}

close $rpt
quit -noprompt
