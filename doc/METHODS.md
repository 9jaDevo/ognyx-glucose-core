# Calculation contract

This package describes one supplied glucose series. It does not validate a sensor, make forecasts, act as an alarm, calculate insulin doses or establish treatment targets. All examples use invented data. The methods below have not been clinically validated.

## Inputs and boundaries

- Pass **mmol/L** only. The library cannot infer units from a number. Convert and validate the source separately. Provide positive, finite observations from one stream, with a UTC timestamp for each actual measurement. Never substitute the sync time.
- Construct a new series for each independent stream. The constructor snapshots the input, orders it by time and folds identical repeats into one reading. Conflicting values at the same instant raise an argument error. Resolve conflicts at the source.
- Choose the interval explicitly. Both thresholds are included. Values strictly lower count below and values strictly higher count above. The library does not round before comparing.
- Sample statistics and daily profiles consume the **whole** supplied series. Filter observations before construction if needed. The elapsed-time calculation takes an explicit window and can use bracketing observations beyond it. Keep bracketing readings out of the sample summary for a narrower period.
- Validate timestamp precision and domain limits in the source adapter. Numeric validation cannot detect a mislabeled unit, implausible value or faulty clock. Use the timestamp precision supported by the Dart runtime.

## Two denominators

The [international time-in-range consensus](https://pmc.ncbi.nlm.nih.gov/articles/PMC6973648/) discusses reporting readings and time in glucose ranges. The interval estimator below is a documented package choice. Device reports can differ.

| Result | Denominator | Missing data |
| --- | --- | --- |
| Sample percentages | Count of unique observations | No samples gives a null summary |
| Estimated TBR, TIR and TAR | Sum of eligible elapsed intervals | No coverage gives null percentages |
| Coverage | Entire requested window | No coverage gives 0% |

Two successive observations define a half-open interval. Use the first value until the second timestamp only when the **original** duration is at most the caller's maximum gap. Intersect eligible intervals with the window, including its start and excluding its end. Exclude the entire interval if the original gap exceeds the limit, even when the overlap is short. Never extend a value beyond the final observation. Durations are estimates under a hold assumption. No synthetic observations are inserted.

The example uses inclusive limits of 3.9 and 10.0 mmol/L, a five-minute gap limit and a 25-minute window.

| Minute | mmol/L | Contribution until next observation |
| ---: | ---: | --- |
| 0 | 3.5 | 2 minutes below |
| 2 | 6.0 | 5 minutes in range |
| 7 | 11.0 | 13 minutes unknown because the gap exceeds 5 minutes |
| 20 | 8.0 | 5 minutes in range |
| 25 | 7.0 | Endpoint only |

Three of five observations are in range (60%). Of the 12 covered minutes, 10 are in range (83.33%). Coverage is 12/25 (48%). The high observation counts in the sample summary but its duration is unknown. **Report coverage and missing duration alongside every time-based percentage.**

## Variability

Use the arithmetic mean and Welford's update for the sum of squared deviations. Treat the accepted observations as the population being described and divide by N, including when N is one. Express [coefficient of variation](https://itl.nist.gov/div898/software/dataplot/refman2/auxillar/coefvari.htm) as 100 times population SD divided by mean. An implementation using the sample divisor N − 1 may differ. No gap filling or time weighting enters these statistics.

## Daily profile

The [AGP overview](https://pmc.ncbi.nlm.nih.gov/articles/PMC8178724/) describes median and percentile bands. This implementation computes descriptive bands for a typical day. It does not reproduce a vendor report or certify data sufficiency.

1. Resolve each instant's UTC offset in the chosen reporting zone. The caller supplies the function. Use historical offsets across daylight saving transitions. The package never consults the host's local zone.
2. Divide the wall-clock day into equal bins starting at midnight. The width must be a whole number of minutes dividing 1440. Both occurrences of a repeated hour belong to the same local date and bin. A skipped hour contributes no samples for that day.
3. Take one median per local date per bin so a day with more readings does not dominate. Across those medians, compute P05, P25, P50, P75 and P95 by [type 7 interpolation](https://stat.ethz.ch/R-manual/R-devel/library/stats/html/quantile.html). For sorted values, interpolate between neighbouring indices at zero-based rank (N − 1) × p for probability p.
4. Show distinct day and sample counts. An empty bin has no bands. A single contributing day gives identical percentiles, which does not establish low variability. The caller determines whether coverage warrants display.

## Trend

Take the two latest observations at or before the supplied UTC instant. Suppress the result if fewer than two exist, the newest exceeds the maximum age, or the pair exceeds the maximum gap. Both limits are inclusive. The signed rate is the difference in mmol/L divided by elapsed minutes. Direction compares unrounded concentrations. No smoothing, clinical trend thresholds or forward projection are applied.

## Cost

For N observations and B profile bins, sorting and deduplication take O(N log N) time and O(N) space. A summary, time estimate or backward trend search takes O(N) worst-case time and O(1) additional space. Profile grouping and sorting take O(N log N + B) time and O(N + B) space assuming constant-time offset lookup and typical map access.
