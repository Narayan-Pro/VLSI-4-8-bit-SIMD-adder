set cells {INV TG GEN TGXOR NOR2G CPLXOR DFF_TG DOMC1 DOMC2 DOMC3 DOMC4
           CLA4_TOP CLA4REG_TOP SIMD8_TOP BASE8_TOP}

file mkdir screenshots
foreach c $cells {
    load $c
    select top cell
    expand
    select clear
    view
    plot svg screenshots/$c.svg
}
quit -noprompt
