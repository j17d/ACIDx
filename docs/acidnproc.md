# acidnproc

acidnproc calculates a balanced NPROC_XI/NPROC_ETA pair for a given NPROC for usage with meshfem3D.

Note that this will not tell you how to balance it as a multiple of NXI/NETA.

## Usage

acidnproc <nproc>

### Example

> acidnproc 192

< NPROC_XI :: 12
< NPROC_ETA :: 16
