program test_misc

use precision, only: wp, pi
use examine, only: exam, summary
use misc, only: resolution, factor_pair, deg2rad, period, compute_nstep

implicit none (type, external)
integer :: xi, eta

real(wp) :: per(2)
integer :: nsteps(2)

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

call exam(deg2rad(180.0_wp), pi, "deg2rad 180", 1.0e-12_wp)
call exam(deg2rad(0.0_wp), 0.0_wp, "deg2rad 0", 1.0e-12_wp)

per = period([10.0_wp, 20.0_wp])

call exam(per(1), 0.1_wp, "period 10", 1.0e-12_wp)
call exam(per(2), 0.05_wp, "period 20", 1.0e-12_wp)

nsteps = compute_nstep([0.1_wp, 0.05_wp], 1.0_wp)
call exam(nsteps(1), 11, "compute_nstep 0.1")
call exam(nsteps(2), 21, "compute_nstep 0.05")

call summary()

end program test_misc
