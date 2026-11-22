program acidstf

! acidstf generates custom source-time functions for use in SPECFEM3D

use, intrinsic :: iso_fortran_env, only: error_unit, output_unit, real64
implicit none (type, external)

integer :: i

integer, parameter :: wp = real64
real(wp), parameter :: pi = acos(-1.0_wp)

real(wp), allocatable :: stf(:)

! shared
real(wp) :: dt, dur, ramp, tot
integer :: stfid
integer :: len

! chirp
real(wp) :: flo, fhi

! sines
real(wp) :: fund
integer :: harm

if (command_argument_count() < 1) then
  write(error_unit, *) "USAGE: acidstf <stfid> ..."
  stop 1
end if

call get_arg_int(1, stfid, "STF ID")

select case (stfid)
case (1)
  ! chirp
  call get_arg_real(2, dt, "DT")
  call get_arg_real(3, tot, "SIM DURATION")
  call get_arg_real(4, dur, "STF DURATION")
  call get_arg_real(5, ramp, "ENVELOPE")
  call get_arg_real(6, flo, "FREQ LBOUND")
  call get_arg_real(7, fhi, "FREQ UBOUND")

  call validate_shared_args(dt, tot, dur, ramp)

  ! high to low sweeps not supported at this time
  if (fhi <= flo) then
    write(error_unit, *) "CANNOT HAVE FREQ UBOUND <= FREQ LBOUND"
    stop 1
  end if

  len = nint(tot / dt)

  allocate(stf(len), source=0.0_wp)

  call chirp(stf, dt, dur, ramp, flo, fhi)

case (2)
  ! sines
  call get_arg_real(2, dt, "DT")
  call get_arg_real(3, tot, "SIM DURATION")
  call get_arg_real(4, dur, "STF DURATION")
  call get_arg_real(5, ramp, "ENVELOPE")
  call get_arg_real(6, fund, "FUNDAMENTAL")
  call get_arg_int(7, harm, "HARMONICS")

  call validate_shared_args(dt, tot, dur, ramp)

  if (fund <= 0.0_wp) then
    write(error_unit, *) "CANNOT HAVE FUNDAMENTAL <= 0"
    stop 1
  end if

  if (harm < 1) then
    write(error_unit, *) "CANNOT HAVE HARMONIC < 1"
    stop 1
  end if

  len = nint(tot / dt)

  allocate(stf(len), source=0.0_wp)

  call sines(stf, dt, dur, ramp, fund, harm)

case default
  write(error_unit, *) "INVALID STF ID"
  stop 1

end select

! trace normalize
stf = stf / maxval(abs(stf))

! write to stdout for piping
do i=1,len
  write(output_unit, "(F30.15)") stf(i)
end do

contains

subroutine chirp(stf, dt, dur, ramp, flo, fhi)
implicit none (type, external)
real(wp), intent(in) :: dt, dur, ramp, flo, fhi
real(wp), intent(inout) :: stf(:)

real(wp) :: env, time, rate, f, phase
integer :: i, nstf

nstf = nint(dur/dt)
rate = (fhi - flo) / (nstf - 1)
f = flo
phase = 0.0_wp

do i=1,nstf
  ! so we get to 0 before dt
  time = (i - 1) * dt
  env = envelope(time, dur, ramp)
  stf(i) = sin(phase) * env
  ! bump frequency and phase every step
  phase = phase + (2.0_wp * pi * f * dt)
  f = f + rate
end do

end subroutine chirp

subroutine sines(stf, dt, dur, ramp, fund, harm)
implicit none (type, external)
real(wp), intent(in) :: dt, dur, ramp, fund
integer, intent(in) :: harm
real(wp), intent(inout) :: stf(:)

integer :: i, j, nstf
real(wp) :: time, env, f

nstf = nint(dur/dt)

do i=1,nstf
  ! so we get to 0 before dt
  time = (i - 1) * dt
  env = envelope(time, dur, ramp)
  do j=1,harm
    f = j * fund
    stf(i) = stf(i) + sin(2.0_wp * pi * f * time) * env
  end do
end do

end subroutine sines

pure function envelope(time, dur, ramp) result(env)
implicit none (type, external)
real(wp), intent(in) :: time, dur, ramp
real(wp) :: env, cut

cut = dur * ramp

! kind of trapezoidal + cosine tapering
if (time < cut) then
  ! left side
  env = 0.5_wp * (1.0_wp - cos(pi * time / cut))
else if (time > dur - cut) then
  ! right side
  env = 0.5_wp * (1.0_wp - cos(pi * (dur - time) / cut))
else
  ! everything in the middle
  env = 1.0_wp
end if

end function envelope

! helper routines for handling command line args
subroutine get_arg_int(pos, store, argname)
implicit none (type, external)
integer, intent(in) :: pos
character(len=*), intent(in) :: argname
integer, intent(out) :: store
character(len=256) :: arg
integer :: ios

call get_command_argument(pos, arg)
read(arg, *, iostat=ios) store
if (ios /= 0) then
  write(error_unit,"(A,A,A,1X,A)") "Bad Argument ", trim(argname), ":", trim(arg)
  stop 1
end if

end subroutine get_arg_int

subroutine get_arg_real(pos, store, argname)
implicit none (type, external)
integer, intent(in) :: pos
character(len=*), intent(in) :: argname
real(wp), intent(out) :: store
character(len=256) :: arg
integer :: ios

call get_command_argument(pos, arg)
read(arg, *, iostat=ios) store
if (ios /= 0) then
  write(error_unit,"(A,A,A,1X,A)") "Bad Argument ", trim(argname), ":", trim(arg)
  stop 1
end if

end subroutine get_arg_real

subroutine validate_shared_args(dt, tot, dur, ramp)
implicit none (type, external)
real(wp), intent(in) :: dt, tot, dur, ramp

if (dt <= 0.0_wp) then
  write(error_unit, *) "CANNOT HAVE DT <= 0"
  stop 1
end if

if (dur <= 0.0_wp) then
  write(error_unit, *) "CANNOT HAVE STF DURATION <= 0"
  stop 1
end if

if (tot <= 0.0_wp) then
  write(error_unit, *) "CANNOT HAVE SIM DURATION <= 0"
  stop 1
end if

if (nint(dur/dt) < 2) then
  write(error_unit, *) "DURATION / DT MUST BE > 1"
  stop 1
end if

if (ramp <= 0.0_wp) then
  write(error_unit, *) "CANNOT HAVE ZERO OR NEGATIVE ENVELOPE"
  stop 1
end if

if (ramp > 0.5_wp) then
  write(error_unit, *) "CANNOT HAVE ENVELOPE > 50% OF SIGNAL DURATION"
  stop 1
end if

if (dur > tot) then
  write(error_unit, *) "STF DURATION EXCEEDS SIM LENGTH"
  stop 1
end if

end subroutine validate_shared_args

end program acidstf

