# acidarr

acidarr generates lists of station coordinates for varying network geometries

This is useful to quickly specify a line of stations, or a grid, or even more exotic geometries

## Usage

Example: acidarr $GEO $PARAMS

Where $GEO is an integer code for a geometry and the $PARAMS are the associated parameters for that given geometry option

### xline
Line of receivers along x-axis

acidarr 1 <n> <d> <ox> <oy> <oz>

Where <n> is number of stations, <d> is spacing, <ox/oy/oz> is offset in x/y/z

### yline
Line of receivers along y-axis

acidarr 2 <n> <d> <ox> <oy> <oz>

Where <n> is number of stations, <d> is spacing, <ox/oy/oz> is offset in x/y/z

### xmidline
Line of receivers along x-axis, middle station missing (shot location)

acidarr 3 <n> <d> <ox> <oy> <oz>

Where <n> is number of stations, <d> is spacing, <ox/oy/oz> is offset in x/y/z

### ymidline
Line receivers along y-axis, middle station missing (shot location)

acidarr 4 <n> <d> <ox> <oy> <oz>

Where <n> is number of stations, <d> is spacing, <ox/oy/oz> is offset in x/y/z

### grid
2-D grid of receivers

acidarr 5 <nx> <ny> <dx> <dy> <ox> <oy> <oz>

Where <nx/ny> is number of stations in x/y axis, <dx/dy> is spacing in x/y, <ox/oy/oz> is the offset in x/y/z

### ring
Circular ring of receivers

acidarr 6 <n> <r> <ox> <oy> <oz>

Where <n> is the number of stations, <r> is the radius of the ring, and <ox/oy/oz> is the offset in x/y/z
