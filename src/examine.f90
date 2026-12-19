module examine

use, intrinsic :: iso_fortran_env, only: output_unit
use precision, only: wp

implicit none (type, external)

private

public :: exam, summary

interface exam
  module procedure exam_int
  module procedure exam_real64
  module procedure exam_str
  module procedure exam_logical
end interface exam

integer :: n_fail = 0
integer :: n_pass = 0

contains

subroutine assert(cond, msg)
logical, intent(in) :: cond
character(*), intent(in) :: msg

if (cond) then
  n_pass = n_pass + 1
  write(output_unit, "(a,1x,a)") "PASS:", msg
else
  n_fail = n_fail + 1
  write(output_unit, "(a,1x,a)") "FAIL:", msg
end if

end subroutine assert

subroutine exam_real64(val, comp, msg, tol)
real(wp), intent(in) :: val, comp, tol
character(*), intent(in) :: msg
character(256) :: detail

if (abs(val - comp) < tol) then
  call assert(.true., msg)
else
  write(detail, "(sp,a,1x,es15.8,2x,a,1x,es15.8,2x,a,1x,es10.3)") "Got:",val,"Exp:",comp,"Tol:",tol
  call assert(.false., msg // " <" // trim(detail) // ">")
end if

end subroutine exam_real64

subroutine exam_int(val, comp, msg)
integer, intent(in) :: val, comp
character(*), intent(in) :: msg
character(256) :: detail

if (val == comp) then
  call assert(.true., msg)
else
  write(detail, "(2(a,1x,i0,1x))") "Got:", val, "Exp:", comp
  call assert(.false., msg // " <" // trim(detail) // ">")
end if

end subroutine exam_int

subroutine exam_str(val, comp, msg)
character(*), intent(in) :: val, comp, msg
character(256) :: detail

if (val == comp) then
  call assert(.true., msg)
else
  write(detail, "(a,a,a,a,a)") 'Got: "', trim(val), '" Exp: "', trim(comp), '"'
  call assert(.false., msg // " <" // trim(detail) // ">")
end if

end subroutine exam_str

subroutine exam_logical(val, msg)
logical, intent(in) :: val
character(*), intent(in) :: msg

call assert(val, msg)

end subroutine exam_logical

subroutine summary()
write(output_unit, "(a,1x,i0)") "PASSED:", n_pass
write(output_unit, "(a,1x,i0)") "FAILED:", n_fail

if (n_fail > 0) then
  stop 1
end if

end subroutine summary

end module examine
