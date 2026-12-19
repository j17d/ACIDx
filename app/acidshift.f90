program acidshift

! acidshift computes the frequency shift expected from a moving source in moving media
! it emits upwind and downwind frequency estimations assuming static receivers

use, intrinsic :: iso_fortran_env, only: output_unit, error_unit
use, non_intrinsic :: argue, only: argue_help, argue_count_exact, argue_value, argue_nonneg
use, non_intrinsic :: precision, only: wp
use, non_intrinsic :: shift_calc, only: upwind, downwind, shift_valid

implicit none (type, external)

real(wp) :: f0, fuw, fdw, vp, vu, vs

call argue_help("acidshift <freq> <wave> <media> <source>")
call argue_count_exact(4)

call parse_args(f0,vp,vu,vs)
call validate_args(f0,vp,vu,vs)

fuw = upwind(f0,vp,vu,vs)
fdw = downwind(f0,vp,vu,vs)

write(output_unit, "(A,1X,G0.17)") "UPWIND:", fuw
write(output_unit, "(A,1X,G0.17)") "DOWNWIND:", fdw

contains

subroutine parse_args(f0, vp, vu, vs)
implicit none (type, external)
real(wp), intent(out) :: f0, vp, vu, vs
call argue_value(1, f0, "SOURCE FREQUENCY [hz]")
call argue_value(2, vp, "WAVE SPEED [m/s]")
call argue_value(3, vu, "MEDIA SPEED [m/s]")
call argue_value(4, vs, "SOURCE SPEED [m/s]")
end subroutine parse_args

subroutine validate_args(f0, vp, vu, vs)
implicit none (type, external)
real(wp), intent(out) :: f0, vp, vu, vs
call argue_nonneg(f0, "SOURCE FREQUENCY [hz]")
call argue_nonneg(vp, "WAVE SPEED [m/s]")
if (.not. shift_valid(vp, vu, vs)) then
  if (vu >= vp) write(error_unit, *) "SUPERSONIC FLOWS N.Y.I."
  if (vs >= vp) write(error_unit, *) "SUPERSONIC SOURCE N.Y.I"
  stop 1
end if
end subroutine validate_args

end program acidshift
