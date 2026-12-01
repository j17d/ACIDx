program acidshift

! acidshift computes the frequency shift expected from a moving source in moving media
! it emits upwind and downwind frequency estimations assuming static receivers

use, intrinsic :: iso_fortran_env, only: output_unit, error_unit
use, non_intrinsic :: argue, only: argue_help, argue_count_exact, argue_value, argue_nonneg
use, non_intrinsic :: precision, only: wp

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
call argue_nonneg(vu, "MEDIA SPEED [m/s]")
call argue_nonneg(vs, "SOURCE SPEED [m/s]")

if (vu >= vp) then
  write(error_unit, *) "SUPERSONIC FLOWS N.Y.I."
  stop 1
end if

if (vs >= vp) then
  write(error_unit, *) "SUPERSONIC SOURCE N.Y.I"
  stop 1
end if

end subroutine validate_args

end program acidshift
