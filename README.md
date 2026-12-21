# ACIDx

*AC*oustic *I*maging of *D*ynamics

ACIDx is a group of programs useful for working on SPECFEM3D-Cartesian models.

It is built with acoustic models in mind, but these tools can be useful for any sort of SPECFEM model.

The 'x' in 'ACIDx' is to indicate that this is considered "experimental" software that is unstable and will change quickly as needs change.

Please see docs/ for more information about the programs, modules, and scripts

Please see LICENSE.md for license information, this project is licensed as GPL-3.0-or-later

This collection of programs has the following required dependencies:
- bash
- fpm
- gfortran
- gnuplot
- GDAL
- SoX
- sed
- AWK

And the following optional dependencies:
- make
- Fortitude

## Build Instructions

You can either build directly with fpm or use the GNU Make wrapper that also copies the bash tools in `tools/`:

```
make local    # installs to ./bin/
make install  # installs everything to ~/.local/bin/
```
