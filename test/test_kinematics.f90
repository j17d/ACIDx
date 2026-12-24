program test_kinematics

use precision, only: wp, pi
use examine, only: exam, summary
use kinematics, only: update_position, apply_rates, update_velocity
use misc, only: deg2rad

implicit none (type, external)

real(wp) :: x, y, z, vx, vy, vz, speed, az, el

call update_velocity(10.0_wp, 0.0_wp, 0.0_wp, vx, vy, vz)
call exam(vx, 0.0_wp, "velocity az0 vx", 1.0e-12_wp)
call exam(vy, 10.0_wp, "velocity az0 vy", 1.0e-12_wp)
call exam(vz, 0.0_wp, "velocity az0 vz", 1.0e-12_wp)

vx = 0.0_wp; vy = 0.0_wp; vz = 0.0_wp
call update_velocity(10.0_wp, deg2rad(90.0_wp), 0.0_wp, vx, vy, vz)
call exam(vx, 10.0_wp, "velocity az10 vx", 1.0e-12_wp)
call exam(vy, 0.0_wp, "velocity az10 vy", 1.0e-12_wp)
call exam(vz, 0.0_wp, "velocity az10 vz", 1.0e-12_wp)

x = 1.0_wp; y = 2.0_wp; z = 3.0_wp
call update_position(x, y, z, 1.0_wp, 2.0_wp, 3.0_wp, 0.5_wp)
call exam(x, 1.5_wp, "update_position x", 1.0e-12_wp)
call exam(y, 3.0_wp, "update_position y", 1.0e-12_wp)
call exam(z, 4.5_wp, "update_position z", 1.0e-12_wp)

speed = 10.0_wp; az = 1.0_wp; el = 2.0_wp
call apply_rates(speed, az, el, 2.0_wp, 0.1_wp, 0.2_wp, 0.5_wp)
call exam(speed, 11.0_wp, "apply_rates speed", 1.0e-12_wp)
call exam(az, 1.05_wp, "apply_rates az", 1.0e-12_wp)
call exam(el, 2.1_wp, "apply_rates el", 1.0e-12_wp)

call summary()

end program test_kinematics
