## ADDED Requirements

### Requirement: Frame-time probe
The project SHALL have a headless probe that plays the real shell solo on named islands and reports, for each, the wall time of a frame (mean, median, 99th percentile and worst) and the scripts that take the most of it, so a slow build is compared with another on the same machine. CI does not run it.

#### Scenario: One offline player on the biggest reef
- **GIVEN** the probe asked for the reef as island 6 with one offline player
- **WHEN** it runs headless
- **THEN** it prints that island's frame times and its dearest scripts with their time a frame, and exits with code 0
