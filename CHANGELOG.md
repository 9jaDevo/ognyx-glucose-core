## 0.1.0-dev.1

- Add immutable, time-ordered glucose observations in mmol/L with explicit conflict handling.
- Calculate sample distributions, mean, population SD and coefficient of variation.
- Estimate time in range using bounded intervals and report missing duration separately.
- Build daily percentile profiles from per-day medians using caller-supplied UTC offsets.
- Describe the most recent observed change subject to freshness and gap limits.
- Include synthetic examples and reference tests with no package dependencies.
