# acidres

acidres computes the required mesh dimension to resolve f_max at v_min

It emits estimates of required dimension for the following cases:
- 2 elements/wavelength (conservative)
- 1.5 elements/wavelength (minimum)

## Usage

acidres <wavespeed> <frequency>

Where <wavespeed> and <frequency> are both positive reals
