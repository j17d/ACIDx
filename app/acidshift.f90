program acidshift

! acidshift computes the frequency shift expected from a moving source in moving media
! it emits upwind and downwind frequency estimations assuming static receivers

use, intrinsic :: iso_fortran_env, only: output_unit, error_unit, real64
use, non_intrinsic :: acidarg, only: acidarg_real
implicit none (type, external)

integer, parameter :: wp = real64

real(wp) :: f0, fuw, fdw, vp, vu, vs

if (command_argument_count() < 4) then
  write(error_unit, *) "Usage: acidshift <freq> <wave> <media> <source>"
  stop 1
end if

call get_and_validate_args(f0,vp,vu,vs)

fuw = upwind(f0,vp,vu,vs)
fdw = downwind(f0,vp,vu,vs)

write(output_unit, "(A,1X,F30.15)") "UPWIND:", fuw
write(output_unit, "(A,1X,F30.15)") "DOWNWIND:", fdw

contains

pure function upwind(f0, vp, vu, vs) result(fs)
implicit none (type, external)
real(wp), intent(in) :: f0, vp, vu, vs
real(wp) :: fs
fs = f0 * ((vp - vu) / (vp - vu + vs))
end function upwind

pure function downwind(f0, vp, vu, vs) result(fs)
implicit none (type, external)
real(wp), intent(in) :: f0, vp, vu, vs
real(wp) :: fs
fs = f0 * ((vp + vu) / (vp + vu - vs))
end function downwind

!subroutine get_arg_real(pos, store, argname)
!implicit none (type, external)
!integer, intent(in) :: pos
!character(len=*), intent(in) :: argname
!real(wp), intent(out) :: store
!character(len=256) :: arg
!integer :: ios
!
!call get_command_argument(pos, arg)
!read(arg, *, iostat=ios) store
!if (ios /= 0) then
!  write(error_unit,"(A,A,A,1X,A)") "Bad Argument ", trim(argname), ":", trim(arg)
!  stop 1
!end if
!
!end subroutine get_arg_real

subroutine check_if_below_zero(val, name)
implicit none (type, external)
character(len=*), intent(in) :: name
real(wp), intent(in) :: val
if (val < 0) then
  write(error_unit, *) name, " < 0"
  stop 1
end if

end subroutine check_if_below_zero

subroutine get_and_validate_args(f0, vp, vu, vs)
implicit none (type, external)
real(wp), intent(out) :: f0, vp, vu, vs

!call get_arg_real(1, f0, "SOURCE FREQUENCY [hz]")
!call get_arg_real(2, vp, "WAVE SPEED [m/s]")
!call get_arg_real(3, vu, "MEDIA SPEED [m/s]")
!call get_arg_real(4, vs, "SOURCE SPEED [m/s]")

call acidarg_real(1, f0, "SOURCE FREQUENCY [hz]")
call acidarg_real(2, vp, "WAVE SPEED [m/s]")
call acidarg_real(3, vu, "MEDIA SPEED [m/s]")
call acidarg_real(4, vs, "SOURCE SPEED [m/s]")

call check_if_below_zero(f0, "SOURCE FREQUENCY [hz]")
call check_if_below_zero(vp, "WAVE SPEED [m/s]")
call check_if_below_zero(vu, "MEDIA SPEED [m/s]")
call check_if_below_zero(vs, "SOURCE SPEED [m/s]")

if (vu >= vp) then
  write(error_unit, *) "SUPERSONIC FLOWS N.Y.I."
  stop 1
end if

if (vs >= vp) then
  write(error_unit, *) "SUPERSONIC SOURCE N.Y.I"
  stop 1
end if

end subroutine get_and_validate_args

end program acidshift
