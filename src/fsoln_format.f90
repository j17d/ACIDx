module fsoln_format

use precision, only: wp

implicit none (type, external)

private

public :: convert_hdur, write_force

contains

pure function convert_hdur(stf, hdur) result(out)
integer, intent(in) :: stf
real(wp), intent(in) :: hdur
real(wp) :: out
out = hdur
if (stf == 1) out = 1/(hdur*2)
end function convert_hdur

subroutine write_force(unit, force, t, hdur, x, y, z, stf, factor, &
    edir, ndir, zdir, external, reuse, external_fname)
integer, intent(in) :: unit, force, stf
real(wp), intent(in) :: t, hdur, x, y, z, factor, edir, ndir, zdir
logical, intent(in) :: external, reuse
character(*), intent(in) :: external_fname
write(unit, "('FORCE',1X,I0)") force
write(unit, "('time shift:',1X,F0.6)") t
write(unit, "('hdurorf0:',1X,F0.6)") convert_hdur(stf, hdur)
write(unit, "('latorUTM:',1X,F0.6)") y
write(unit, "('longorUTM:',1X,F0.6)") x
write(unit, "('depth:',1X,F0.6)") z
write(unit, "('source time function:',1X,I0)") stf
write(unit, "('factor force source:',1X,ES8.2E2)") factor
write(unit, "('component dir vect source E:',1X,ES9.2E2)") edir
write(unit, "('component dir vect source N:',1X,ES9.2E2)") ndir
write(unit, "('component dir vect source Z_UP:',1X,ES9.2E2)") zdir
if (external) then
  if (reuse .and. force > 1) then
    write(unit, "(a)") "reuse"
  else
    write(unit, "(a)") external_fname
  end if
end if
end subroutine write_force

end module fsoln_format
