# Release notes

## Version 1.1.1
* Corrected package ID

## Version 1.1.0
* Migrated project and packaging configuration to `matlab.toml`,
  requiring MATLAB R2026b for development and release builds.
* Retained MATLAB R2025a compatibility for running the examples.
* Corrected the put-price calculation to use the second output
  of `blsprice`.
* Combined call-based and put-based forecast samples by pooling
  them, preserving the uncertainty in the final fan chart.
* Updated MATLAB Online configuration and the README launch link.
* Required successful tests and build checks before publication.

## Version 1.0.9

* Added support for `code font` in release notes

## Version 1.0.8

* Fixed typo in release action

## Version 1.0.7

* Extracted release notes using MATLAB code

## Version 1.0.6

* Updated README with badge

## Version 1.0.5

* Updated to plain-text Live Script
* Exported script to PDF for viewing on GitHub