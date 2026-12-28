# Five glucose readings, three percentages

**Why the same five observations can give 60% in range, 83.3% time in range and 48% coverage.**

[Try the interactive Flutter example](https://ognjenobradovic.github.io/ognyx-glucose-core/) · [Dart source](../example/ognyx_glucose_core_example.dart) · [Calculation contract](METHODS.md)

A developer comparing a chart with a report might expect the percentages to agree. Before changing either calculation, check the denominator. One counts samples, another counts elapsed minutes, and a third tells you how many minutes could be accounted for at all.

This worked example uses invented measurements. The interval from 3.9 through 10.0 mmol/L and the sampling rules below are inputs to the example. This is a software demonstration with no treatment recommendations.

## Start with the timestamps

| Minute | mmol/L | Count as a sample | Time attributed with a five-minute gap limit |
| ---: | ---: | --- | --- |
| 0 | 3.5 | Below | 2 minutes below |
| 2 | 6.0 | In range | 5 minutes in range |
| 7 | 11.0 | Above | Unknown for the next 13 minutes |
| 20 | 8.0 | In range | 5 minutes in range |
| 25 | 7.0 | In range | Closes the window |

Three of five samples fall inside the bounds. The sample percentage is **60%**. That includes the observation at minute 25, even though it contributes no following time.

## What happened during those 13 minutes?

We know the values at minutes 7 and 20. We do not know when the glucose crossed the upper limit between them. This library uses a bounded hold estimate. If the time between two observations is at most the chosen limit, the earlier value represents the interval. Otherwise the entire interval is unaccounted for.

At a five-minute limit, the eligible intervals cover 2 + 5 + 5 = 12 minutes. Ten of those minutes are in range. The **estimated time in range is 10/12, or 83.3%**, and **coverage is 12/25, or 48%**. The apparent precision of the first number can be misleading if the second is hidden.

![Diagram of the five synthetic readings and the missing interval](images/coverage.svg)

## Change the assumption, keep every observation

In the explorer, change **Maximum gap**. All four scenarios still have 60% of samples in range.

| Limit | Estimated minutes in range | Covered minutes | Time in range | Coverage |
| ---: | ---: | ---: | ---: | ---: |
| 1 minute | 0 | 0 | Unavailable | 0% |
| 2 minutes | 0 | 2 | 0% | 8% |
| 5 minutes | 10 | 12 | 83.3% | 48% |
| 13 minutes | 10 | 25 | 40% | 100% |

At 13 minutes the estimator attributes the whole gap to the earlier high value. Coverage becomes 100% under that assumption. The sensor has provided no extra evidence. Select a gap policy for the data source before looking at the resulting percentage.

## Three checks for an implementation

1. **Handle an empty denominator explicitly.** The first row has no evidence for a time percentage. In the second, two minutes are accounted for and neither is in range.
2. **Test the original gap before clipping.** Zooming to minutes 9–11 does not make the 13-minute gap between observations reliable.
3. **Keep source times stable.** Replaying a reading after reconnect should not make the sample newer or add another vote.

The [international consensus on time in range](https://pmc.ncbi.nlm.nih.gov/articles/PMC6973648/) describes reporting time and readings across glucose ranges. The gap rule in this example is an engineering choice. Other reporting systems may use a different one.

Our [reference checks](../test/reference_test.dart) compare interval accounting with a separate minute-by-minute calculation on synthetic, minute-aligned data. Try a counterexample in [Discussions](https://github.com/OgnjenObradovic/ognyx-glucose-core/discussions). Use invented timestamps and values only.
