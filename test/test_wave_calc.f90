program test_wave_calc

use precision, only: wp
use examine, only: exam, summary
use wave_calc, only: resolution, factor_pair

implicit none (type, external)
integer :: xi, eta

call exam(resolution(3000.0_wp, 10.0_wp), 300.0_wp, "resolution 3000/10", 1.0e-9_wp)
call exam(resolution(1500.0_wp, 3.0_wp), 500.0_wp, "resolution 1500/3", 1.0e-9_wp)

call factor_pair(12, xi, eta)
call exam(xi, 3, "factor_pair 12 xi")
call exam(eta, 4, "factor_pair 12 eta")

call factor_pair(7, xi, eta)
call exam(xi, 1, "factor_pair 7 xi")
call exam(eta, 7, "factor_pair 7 eta")

call factor_pair(36, xi, eta)
call exam(xi, 6, "factor_pair 36 xi")
call exam(eta, 6, "factor_pair 36 eta")

call summary()

end program test_wave_calc
