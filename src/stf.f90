module stf

use precision, only: wp, pi

implicit none (type, external)

private

public :: chirp, sines, envelope, validstf

contains

subroutine chirp(stf, dt, dur, ramp, flo, fhi)
real(wp), intent(in) :: dt, dur, ramp, flo, fhi
real(wp), intent(inout) :: stf(:)
real(wp) :: env, time, rate, f, phase
integer :: i, nstf
nstf = nint(dur/dt)
rate = (fhi - flo) / (nstf - 1)
f = flo
phase = 0.0_wp
do i=1,nstf
  time = (i - 1) * dt
  env = envelope(time, dur, ramp)
  stf(i) = sin(phase) * env
  phase = phase + (2.0_wp * pi * f * dt)
  f = f + rate
end do
end subroutine chirp

subroutine sines(stf, dt, dur, ramp, fund, harm)
real(wp), intent(in) :: dt, dur, ramp, fund
integer, intent(in) :: harm
real(wp), intent(inout) :: stf(:)
integer :: i, j, nstf
real(wp) :: time, env, f
nstf = nint(dur/dt)
do i=1,nstf
  time = (i - 1) * dt
  env = envelope(time, dur, ramp)
  do j=1,harm
    f = j * fund
    stf(i) = stf(i) + sin(2.0_wp * pi * f * time) * env
  end do
end do
end subroutine sines

pure function envelope(time, dur, ramp) result(env)
real(wp), intent(in) :: time, dur, ramp
real(wp) :: env, cut
cut = dur * ramp

! check if time is outside [0, dur]
if (time < 0.0_wp .or. time > dur) then
  env = 0.0_wp
  return
end if

! if cut ends up being zero then we have a rectangular env
if (cut == 0.0_wp) then
  env = 1.0_wp
  return
end if

if (time < cut) then
  env = 0.5_wp * (1.0_wp - cos(pi * time / cut))
else if (time > dur - cut) then
  env = 0.5_wp * (1.0_wp - cos(pi * (dur - time) / cut))
else
  env = 1.0_wp
end if
end function envelope

pure function validstf(dt, tot, dur, ramp) result(ok)
real(wp), intent(in) :: dt, tot, dur, ramp

logical :: ok

ok = .false.

if (.not. (dt >= 0.0_wp)) return
if (.not. (dur >= 0.0_wp)) return
if (.not. (tot >= 0.0_wp)) return
if (.not. (ramp >= 0.0_wp)) return
if (dt == 0.0_wp) return
if (nint(dur/dt) < 2) return
if (ramp > 0.5_wp) return
if (dur > tot) return

ok = .true.

end function validstf

end module stf
