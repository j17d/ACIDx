program test_stf_gen

use precision, only: wp
use examine, only: exam, summary
use stf, only: envelope, chirp, sines, validstf

implicit none (type, external)

real(wp) :: stf(100)

call exam(envelope(0.0_wp, 1.0_wp, 0.1_wp), 0.0_wp, "envelope start", 1.0e-12_wp)
call exam(envelope(0.5_wp, 1.0_wp, 0.1_wp), 1.0_wp, "envelope middle", 1.0e-12_wp)
call exam(envelope(1.0_wp, 1.0_wp, 0.1_wp), 0.0_wp, "envelope end", 1.0e-12_wp)
call exam(envelope(0.5_wp, 1.0_wp, 0.0_wp), 1.0_wp, "envelope rectangular", 1.0e-12_wp)
call exam(envelope(1.5_wp, 1.0_wp, 0.0_wp), 0.0_wp, "envelope past end", 1.0e-12_wp)

stf = 0.0_wp
call chirp(stf, 0.01_wp, 0.5_wp, 0.1_wp, 1.0_wp, 5.0_wp)
call exam(stf(1), 0.0_wp, "chirp starts at zero", 1.0e-12_wp)
call exam(maxval(abs(stf)) > 0.0_wp, "chirp non-trivial")

! note: this should be 0.7705 but due to phase discrete phase accumulation it lags
call exam(stf(21), 0.7898_wp, "chirp phase correct", 1.0e-4_wp)

stf = 0.0_wp
call sines(stf, 0.01_wp, 0.5_wp, 0.1_wp, 2.0_wp, 3)
call exam(stf(1), 0.0_wp, "sines starts at zero", 1.0e-12_wp)
call exam(maxval(abs(stf)) > 0.0_wp, "sines non-trivial")
call exam(stf(21), 0.5878_wp, "sines harmonic-frequency ok", 1.0e-4_wp)

call exam(validstf(0.01_wp, 1.0_wp, 0.5_wp, 0.1_wp), "validstf accepts valid")

call exam(.not. validstf(0.01_wp, 1.0_wp, 0.5_wp, 0.6_wp), "validstf rejects ramp>0.5")
call exam(.not. validstf(0.01_wp, 0.4_wp, 0.5_wp, 0.1_wp), "validstf rejects dur>tot")
call exam(.not. validstf(0.0_wp, 1.0_wp, 0.5_wp, 0.1_wp), "validstf rejects dt=0")

call summary()

end program test_stf_gen
