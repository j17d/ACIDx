program acidfsoln

! acidfsoln takes acidsrc-style output and turns it into a SPECFEM3D FORCESOLUTION
! This is basically just a reformatting operation
! I thought it was best to separate generator from formatting
! This allows for alternative force-point generators without repeating formatting code

use, intrinsic :: iso_fortran_env, only: input_unit, output_unit, iostat_end
use, non_intrinsic :: precision, only: wp
use, non_intrinsic :: argue, only: argue_fallback, argue_help

implicit none (type, external)

character(len=256) :: arg
integer :: ios

real(wp) :: t, hdur, x, y, z
logical :: external, reuse
character(len=:), allocatable :: external_fname

integer :: stf, force
real(wp) :: factor, edir, ndir, zdir

call argue_help("(args optional) acidfsoln <stf> <external> <reuse> <factor> <edir> <ndir> <zdir>")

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
  ! expected input: F0.6,1X,F0.6,1X,F0.6,1X,F0.6,1X,F0.6
  read(input_unit, *, iostat=ios) t, hdur, x, y, z
  if ((ios == iostat_end) .or. (ios /= 0)) exit
  ! convert hdur to frequency if stf = 1 (ricker), just overwriting variable
  if (stf == 1) hdur = 1/(hdur*2)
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
  if (external) then
    if (reuse .and. force > 1) then
      write(output_unit, "(a)") "reuse"
    else
      write(output_unit, "(a)") external_fname
    end if
  end if
  force = force + 1
end do

end program acidfsoln
