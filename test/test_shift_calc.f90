program test_shift_calc

use precision, only: wp
use examine, only: exam, summary
use shift_calc, only: upwind, downwind, shift_valid

implicit none (type, external)

call exam(upwind(100.0_wp, 1500.0_wp, 0.0_wp, 0.0_wp), 100.0_wp, "upwind stationary", 1.0e-9_wp)
call exam(downwind(100.0_wp, 1500.0_wp, 0.0_wp, 0.0_wp), 100.0_wp, "downwind stationary", 1.0e-9_wp)

call exam(upwind(100.0_wp, 1500.0_wp, 10.0_wp, 20.0_wp), &
  100.0_wp*(1490.0_wp/1510.0_wp), "upwind moving", 1.0e-9_wp)
call exam(downwind(100.0_wp, 1500.0_wp, 10.0_wp, 20.0_wp), &
  100.0_wp*(1510.0_wp/1490.0_wp), "downwind moving", 1.0e-9_wp)

call exam(shift_valid(1500.0_wp, 10.0_wp, 20.0_wp), "shift_valid accepts subsonic")
call exam(.not. shift_valid(1500.0_wp, 1500.0_wp, 20.0_wp), "shift_valid rejects supersonic flow")
call exam(.not. shift_valid(1500.0_wp, 10.0_wp, 2000.0_wp), "shift_valid rejects supersonic source")

call summary()

end program test_shift_calc
