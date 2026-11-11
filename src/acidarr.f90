program acidarr
implicit none

contains

subroutine cli_arg_int(pos, arg, store, argname)
implicit none
integer, intent(in) :: pos
integer :: ios
character(len=256), intent(inout) :: arg
character(len=16), intent(in) :: argname
integer, intent(inout) :: store

call get_command_argument(pos, arg)
read(arg, *, iostat=ios) store
if (ios /= 0) then
  write(*,'(A,A,A,X,A)') "Bad Argument ", trim(argname) ":", trim(arg)
  stop 1
end if

end subroutine cli_arg_int


subroutine cli_arg_real(pos, arg, store, argname)
implicit none
integer, intent(in) :: pos
integer :: ios
character(len=256), intent(inout) :: arg
character(len=16), intent(in) :: argname
real, intent(inout) :: store

call get_command_argument(pos, arg)
read(arg, *, iostat=ios) store
if (ios /= 0) then
  write(*,'(A,A,A,X,A)') "Bad Argument ", trim(argname) ":", trim(arg)
  stop 1
end if

end subroutine cli_arg_real

end program acidarr
