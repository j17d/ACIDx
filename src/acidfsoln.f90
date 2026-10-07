program acidfsoln
use iso_fortran_env, only: real64, input_unit, output_unit, iostat_end
integer, parameter :: wp = real64
character(len=256) :: arg
integer :: ios

real(wp) :: t, hdur, x, y, z

integer :: stf, force
real(wp) :: factor, edir, ndir, zdir

! character(len=*), parameter :: input_fmt = '(F0.6,X,F0.6,X,F0.6,X,F0.6,X,F0.6)'
character(len=*), parameter :: force_fmt = '("FORCE",X,I0)'
character(len=*), parameter :: time_fmt = '("time shift:",X,F0.6)'
character(len=*), parameter :: hdur_fmt = '("hdurorf0:",X,F0.6)'
character(len=*), parameter :: lat_fmt = '("latorUTM:",X,F0.6)'
character(len=*), parameter :: long_fmt = '("longorUTM:",X,F0.6)'
character(len=*), parameter :: depth_fmt = '("depth:",X,F0.6)'
character(len=*), parameter :: stf_fmt = '("source time function:",X,I0)'
character(len=*), parameter :: factor_fmt = '("factor force source:",X,ES8.2E2)'
character(len=*), parameter :: edir_fmt = '("component dir vect source E:",X,ES9.2E2)'
character(len=*), parameter :: ndir_fmt = '("component dir vect source N:",X,ES9.2E2)'
character(len=*), parameter :: zdir_fmt = '("component dir vect source Z_UP:",X,ES9.2E2)'

call get_command_argument(1, arg)
read(arg, *, iostat=ios) stf
if (ios /= 0) stf = 0

call get_command_argument(2, arg)
read(arg, *, iostat=ios) factor
if (ios /= 0) factor = 1.0E+05_wp

call get_command_argument(3, arg)
read(arg, *, iostat=ios) edir
if (ios /= 0) edir = 1.0E+00_wp

call get_command_argument(3, arg)
read(arg, *, iostat=ios) ndir
if (ios /= 0) ndir = 1.0E+00_wp

call get_command_argument(3, arg)
read(arg, *, iostat=ios) zdir
if (ios /= 0) zdir = 1.0E+00_wp

force = 1
do
  read(input_unit, *, iostat=ios) t, hdur, x, y, z
  if ((ios == iostat_end) .or. (ios /= 0)) exit
  write(output_unit, force_fmt) force
  write(output_unit, time_fmt) t
  write(output_unit, hdur_fmt) hdur
  write(output_unit, lat_fmt) y
  write(output_unit, long_fmt) x
  write(output_unit, depth_fmt) z
  write(output_unit, stf_fmt) stf
  write(output_unit, factor_fmt) factor
  write(output_unit, edir_fmt) edir
  write(output_unit, ndir_fmt) ndir
  write(output_unit, zdir_fmt) zdir
  force = force + 1
end do

end program acidfsoln
