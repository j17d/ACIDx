program acidfsoln

! acidfsoln takes acidsrc-style output and turns it into a SPECFEM3D FORCESOLUTION

use, intrinsic :: iso_fortran_env, only: input_unit, output_unit, iostat_end
use, non_intrinsic :: precision, only: wp
use, non_intrinsic :: argue, only: argue_fallback, argue_help
use, non_intrinsic :: fsoln, only: write_force

implicit none (type, external)

integer :: ios
real(wp) :: t, hdur, x, y, z
logical :: external, reuse
character(len=:), allocatable :: external_fname
integer :: stf, force
real(wp) :: factor, edir, ndir, zdir

call argue_help("(args optional) acidfsoln <stf> <external> <reuse> <external_fname> <factor> <edir> <ndir> <zdir>")
call argue_fallback(1, stf, 0)
call argue_fallback(2, external, .false.)
call argue_fallback(3, reuse, .false.)
call argue_fallback(4, external_fname, "/dev/null")
call argue_fallback(5, factor, 1.0E+05_wp)
call argue_fallback(6, edir, 1.0E+00_wp)
call argue_fallback(7, ndir, 1.0E+00_wp)
call argue_fallback(8, zdir, 1.0E+00_wp)

force = 1
do
  read(input_unit, *, iostat=ios) t, hdur, x, y, z
  if ((ios == iostat_end) .or. (ios /= 0)) exit
  call write_force(output_unit, force, t, hdur, x, y, z, stf, factor, &
    edir, ndir, zdir, external, reuse, external_fname)
  force = force + 1
end do

end program acidfsoln
