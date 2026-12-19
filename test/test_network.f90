program test_network

use precision, only: wp
use examine, only: exam, summary
use network, only: xline, yline, xmidline, grid, ring, validline

implicit none (type, external)

real(wp), allocatable :: c(:,:)

call xline(5, 2.0_wp, 10.0_wp, 20.0_wp, 30.0_wp, c)
call exam(size(c, 2), 5, "xline count")
call exam(c(1,1), 6.0_wp, "xline first x", 1.0e-9_wp)
call exam(c(1,5), 14.0_wp, "xline last x", 1.0e-9_wp)
call exam(c(2,3), 20.0_wp, "xline y offset", 1.0e-9_wp)

call yline(3, 2.0_wp, 0.0_wp, 0.0_wp, 0.0_wp, c)
call exam(c(2,2), 0.0_wp, "yline centred", 1.0e-9_wp)

call xmidline(5, 2.0_wp, 0.0_wp, 0.0_wp, 0.0_wp, c)
call exam(size(c, 2), 4, "xmidline omits centre")

call grid(2, 3, 1.0_wp, 1.0_wp, 0.0_wp, 0.0_wp, 0.0_wp, c)
call exam(size(c, 2), 6, "grid count")

call ring(5.0_wp, 4, 0.0_wp, 0.0_wp, 0.0_wp, c)
call exam(c(1,1), 5.0_wp, "ring first x", 1.0e-9_wp)
call exam(c(2,2), 5.0_wp, "ring second y", 1.0e-9_wp)

call exam(validline(3, 1.0_wp), "validline accepts")
call exam(.not. validline(0, 1.0_wp), "validline rejects n<1")
call exam(.not. validline(3, 0.0_wp), "validline rejects d<=0")

call summary()

end program test_network
