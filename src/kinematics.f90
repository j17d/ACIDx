module kinematics

use precision, only: wp, pi
use misc, only: period, deg2rad, compute_nstep

implicit none (type, external)

private

public :: update_position, apply_rates, update_velocity

contains

subroutine update_position(x_tmp, y_tmp, z_tmp, vx, vy, vz, dt)
real(wp), intent(in) :: vx, vy, vz, dt
real(wp), intent(inout) :: x_tmp, y_tmp, z_tmp
x_tmp = x_tmp + vx * dt
y_tmp = y_tmp + vy * dt
z_tmp = z_tmp + vz * dt
end subroutine update_position

subroutine apply_rates(speed_tmp, az_tmp, el_tmp, d_speed, d_az, d_el, dt)
real(wp), intent(in) :: d_speed, d_az, d_el, dt
real(wp), intent(inout) :: speed_tmp, az_tmp, el_tmp
speed_tmp = speed_tmp + d_speed * dt
az_tmp = az_tmp + d_az * dt
el_tmp = el_tmp + d_el * dt
end subroutine apply_rates

subroutine update_velocity(speed, az, el, vx, vy, vz)
real(wp), intent(in) :: speed, az, el
real(wp), intent(out) :: vx, vy, vz
vx = cos(el) * sin(az) * speed
vy = cos(el) * cos(az) * speed
vz = sin(el) * speed
end subroutine update_velocity

end module kinematics
