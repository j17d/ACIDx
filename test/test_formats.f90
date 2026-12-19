program test_formats

use precision, only: wp
use examine, only: exam, summary
use fsoln_format, only: convert_hdur
use station_format, only: station_line

implicit none (type, external)

call exam(convert_hdur(0, 0.5_wp), 0.5_wp, "convert_hdur stf=0 unchanged", 1.0e-12_wp)
call exam(convert_hdur(1, 0.5_wp), 1.0_wp, "convert_hdur stf=1 converts", 1.0e-12_wp)

call exam(trim(station_line("P", 1, "S", 1.0_wp, 2.0_wp, 3.0_wp)), &
  "P1 S 2.0 1.0 .0 3.0", "station_line format")

call exam(trim(station_line("M", 12, "ACID", 4.0_wp, 5.0_wp, 6.0_wp)), &
  "M12 ACID 5.0 4.0 .0 6.0", "station_line defaults shape")

call summary()

end program test_formats
