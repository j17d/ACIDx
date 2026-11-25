# aciddat

- aciddat converts GeoTIFF DEMs to .dat files
- This makes the DEM ingestible by xmeshfem3D when building interfaces
- It requires GDAL and awk

## Usage

bash aciddat.bash --dem <path> --dat <path> --size <width> <height>

Example: bash aciddat.bash --dem test.tif --dat test.dat --size 100 100

This will emit a .dat file that you can use with xmeshfem3D when building models
