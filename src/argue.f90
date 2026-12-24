module argue

use, intrinsic :: iso_fortran_env, only: output_unit, error_unit
use precision, only: wp

implicit none (type, external)

private

public :: argue_value, argue_fallback, argue_nonneg
public :: argue_count_exact, argue_count_min
public :: argue_help

interface argue_value
  module procedure value_real64
  module procedure value_int
  module procedure value_string
  module procedure value_bool
end interface argue_value

interface argue_fallback
  module procedure fallback_real64
  module procedure fallback_int
  module procedure fallback_bool
  module procedure fallback_string
end interface argue_fallback

interface argue_nonneg
  module procedure nonneg_real64
  module procedure nonneg_int
end interface argue_nonneg

contains


subroutine value_real64(pos, store, argname)

integer, intent(in) :: pos
character(len=*), intent(in) :: argname
real(wp), intent(out) :: store
character(len=256) :: arg
integer :: ios

call get_command_argument(pos, arg)
read(arg, *, iostat=ios) store
if (ios /= 0) then
  call error_out("Bad Argument " // trim(argname) // ": " // trim(arg))
end if

end subroutine value_real64


subroutine value_int(pos, store, argname)

integer, intent(in) :: pos
character(len=*), intent(in) :: argname
integer, intent(out) :: store
character(len=256) :: arg
integer :: ios

call get_command_argument(pos, arg)
read(arg, *, iostat=ios) store
if (ios /= 0) then
  call error_out("Bad Argument " // trim(argname) // ": " // trim(arg))
end if

end subroutine value_int

subroutine value_bool(pos, store, argname)

integer, intent(in) :: pos
character(len=*), intent(in) :: argname
logical, intent(out) :: store
character(len=256) :: arg
integer :: ios

call get_command_argument(pos, arg)
read(arg, *, iostat=ios) store
if (ios /= 0) then
  call error_out("Bad Argument " // trim(argname) // ": " // trim(arg))
end if

end subroutine value_bool

subroutine value_string(pos, store, argname)

character(len=*), intent(in) :: argname
character(len=:), allocatable, intent(out) :: store
integer, intent(in) :: pos
character(len=256) :: arg
integer :: length, status

call get_command_argument(pos, length=length, status=status)

if (status /=0) then
  call error_out("Cannot locate argument " // trim(argname))
end if

allocate(character(len=length) :: store)

call get_command_argument(pos, value=store, status=status)

if (status /= 0) then
  call error_out("Can't load arg: " // trim(argname))
end if

end subroutine value_string


subroutine fallback_string(pos, store, default)

character(len=*), intent(in) :: default
character(len=:), allocatable, intent(out) :: store
integer, intent(in) :: pos
integer :: length, status

call get_command_argument(pos, length=length, status=status)

if (status /=0) then
  store = default
  return
end if

allocate(character(len=length) :: store)

call get_command_argument(pos, value=store, status=status)

if (status /= 0) then
  store = default
  return
end if

if (store == "") then
  store = default
  return
end if

end subroutine fallback_string


subroutine fallback_real64(pos, store, default)

integer, intent(in) :: pos
real(wp), intent(out) :: store
real(wp), intent(in) :: default
character(len=256) :: arg
integer :: ios

call get_command_argument(pos, arg)
read(arg, *, iostat=ios) store
if (ios /= 0) store = default

end subroutine fallback_real64


subroutine fallback_int(pos, store, default)

integer, intent(in) :: pos
integer, intent(out) :: store
integer, intent(in) :: default
character(len=256) :: arg
integer :: ios

call get_command_argument(pos, arg)
read(arg, *, iostat=ios) store
if (ios /= 0) store = default

end subroutine fallback_int

subroutine fallback_bool(pos, store, default)

integer, intent(in) :: pos
logical, intent(out) :: store
logical, intent(in) :: default
character(len=256) :: arg
integer :: ios

call get_command_argument(pos, arg)
read(arg, *, iostat=ios) store
if (ios /= 0) store = default

end subroutine fallback_bool

subroutine nonneg_real64(arg, msg)

real(wp), intent(in) :: arg
character(len=*), intent(in) :: msg

! this way covers NaNs, but not +inf
! I love IEEE floating point numbers
if ( .not. (arg >= 0.0_wp)) then
  call error_out(msg)
end if

end subroutine nonneg_real64


subroutine nonneg_int(arg, msg)

integer, intent(in) :: arg
character(len=*), intent(in) :: msg

if (arg <= 0) then
  call error_out(msg)
end if

end subroutine nonneg_int


subroutine argue_count_exact(n)

integer, intent(in) :: n
integer :: count
character(len=8) :: count_char, n_char

count = command_argument_count()

write(n_char, "(i0)") n
write(count_char, "(i0)") count

if (count /= n) then
  call error_out("Incorrect Arg Count " // trim(count_char) // ", Expected " // n_char)
end if

end subroutine argue_count_exact


subroutine argue_count_min(n)

integer, intent(in) :: n
integer :: count
character(len=8) :: count_char, n_char

count = command_argument_count()

write(n_char, "(i0)") n
write(count_char, "(i0)") count

if (count < n) then
  call error_out("Too Few Args " // trim(count_char) // ", Expected At Least " // n_char)
end if

end subroutine argue_count_min


subroutine argue_help(msg)

character(len=*), intent(in) :: msg
integer :: count
character(len=256) :: arg
integer :: i

count = command_argument_count()

do i=1,count
  call get_command_argument(i, arg)

  select case (arg)
  case ("h", "help")
    write(output_unit, "(a)") trim(msg)
    stop 0
  case ("-h", "--help")
    write(output_unit, "(a)") trim(msg)
    stop 0
  case default
    cycle
  end select

end do

end subroutine argue_help


subroutine error_out(msg)

character(len=*), intent(in) :: msg

write(error_unit, "(a)") trim(msg)
stop 1

end subroutine error_out

end module argue
