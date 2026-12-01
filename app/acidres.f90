program acidres

use, intrinsic :: iso_fortran_env, only: output_unit
use, non_intrinsic :: precision, only: wp
use, non_intrinsic :: argue, only: argue_value, argue_nonneg, argue_count_exact, argue_help

implicit none (type, external)

real(wp) :: c, f, l

call argue_help("acidres <wavespeed> <frequency>")

call argue_count_exact(2)

call argue_value(1, c, "Wavespeed [m/s]")
call argue_value(2, f, "Frequency [hz]")

call argue_nonneg(c, "Postive wavespeed required!")
call argue_nonneg(f, "Postive frequency required!")

l = resolution(c, f)

write(output_unit, "(a,1x,f0.3)") "WAVELENGTH:", l
write(output_unit, "(a,1x,f0.3)") "MESH RES @ 1.5E/l:", l/1.5_wp
write(output_unit, "(a,1x,f0.3)") "MESH RES @ 2E/l:", l/2.0_wp

contains

pure function resolution(c, f) result(l)

real(wp), intent(in) :: c, f
real(wp) :: l

l = c / f

end function resolution

end program acidres
