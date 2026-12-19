module shift_calc

use precision, only: wp

implicit none (type, external)

private

public :: upwind, downwind, shift_valid

contains

pure function upwind(f0, vp, vu, vs) result(fs)
real(wp), intent(in) :: f0, vp, vu, vs
real(wp) :: fs
fs = f0 * ((vp - vu) / (vp - vu + vs))
end function upwind

pure function downwind(f0, vp, vu, vs) result(fs)
real(wp), intent(in) :: f0, vp, vu, vs
real(wp) :: fs
fs = f0 * ((vp + vu) / (vp + vu - vs))
end function downwind

pure function shift_valid(vp, vu, vs) result(ok)
real(wp), intent(in) :: vp, vu, vs
logical :: ok
ok = (vu < vp) .and. (vs < vp)
end function shift_valid

end module shift_calc
