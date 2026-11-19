program acidfsoln

! acidfsoln takes acidsrc-style output and turns it into a SPECFEM3D FORCESOLUTION
! This is basically just a reformatting operation
! I thought it was best to separate generator from formatting
! This allows for alternative force-point generators without repeating formatting code

use, intrinsic :: iso_fortran_env, only: real64, input_unit, output_unit, iostat_end
implicit none (type, external)

integer, parameter :: wp = real64
character(len=256) :: arg
integer :: ios

real(wp) :: t, hdur, x, y, z

integer :: stf, force
real(wp) :: factor, edir, ndir, zdir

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
  ! expected input: F0.6,1X,F0.6,1X,F0.6,1X,F0.6,1X,F0.6
  read(input_unit, *, iostat=ios) t, hdur, x, y, z
  if ((ios == iostat_end) .or. (ios /= 0)) exit
  write(output_unit, "('FORCE',1X,I0)") force
  write(output_unit, "('time shift:',1X,F0.6)") t
  write(output_unit, "('hdurorf0:',1X,F0.6)") hdur
  write(output_unit, "('latorUTM:',1X,F0.6)") y
  write(output_unit, "('longorUTM:',1X,F0.6)") x
  write(output_unit, "('depth:',1X,F0.6)") z
  write(output_unit, "('source time function:',1X,I0)") stf
  write(output_unit, "('factor force source:',1X,ES8.2E2)") factor
  write(output_unit, "('component dir vect source E:',1X,ES9.2E2)") edir
  write(output_unit, "('component dir vect source N:',1X,ES9.2E2)") ndir
  write(output_unit, "('component dir vect source Z_UP:',1X,ES9.2E2)") zdir
  force = force + 1
end do

end program acidfsoln
