# What is `financial-tools`?
`financial-tools` is a collection of functions I created (and use) for my own projects. Certain problems regarding datasets and analysis can be generalized, meaning that once they are solved, the solutions can be reused.

## How I work on these functions

<p align="center">
  <img src="assets/workflow.svg" alt="Step 1: I write the function → Step 2: short review with AI → Step 3: I review the AI suggestions → Push / use in production" width="420">
</p>

Regarding step 2, I avoid having the AI generate the functions from scratch. AI tends to produce over-engineered code, so I prefer to write it myself and then use AI to run a logic check.

# Functions

The full documentation of each function is in its help text: type `help FunctionName` in MATLAB, or open the file. `help financial-tools` prints this index.

✅ ready · 🚧 work in progress

### Data management 🧮

| Function | What it does | Status |
|---|---|:---:|
| [`FittingData`](FittingData.m) | Turns a stacked timetable into a wide one (one column per category), like `unstack` | ✅ |
| [`CheckColumns`](CheckColumns.m) | Checks that two timetables have the same variables and puts them in the same order | ✅ |
| [`RollingWindow`](RollingWindow.m) | Timerange of `m` months starting from a date, ending at month-end | ✅ |
| [`HoldingWindows`](HoldingWindows.m) | Holding-period timeranges (t(k), t(k+1)] between rebalancing dates | ✅ |

### Data quality and statistics ⌨️

| Function | What it does | Status |
|---|---|:---:|
| [`BadData`](BadData.m) | Finds NaN, Inf and zero values and warns with their percentage | ✅ |
| [`OutliersManagement`](OutliersManagement.m) | Detects and replaces outliers, reports their share before and after | ✅ |
| [`StationarityTests`](StationarityTests.m) | ADF, PP and KPSS stationarity tests on each column of a timetable | ✅ |

### Portfolio construction 📈

| Function | What it does | Status |
|---|---|:---:|
| [`PortfolioConvexReturnCombination`](PortfolioConvexReturnCombination.m) | Mean-variance frontier with a convex combination of two return definitions (e.g. momentum and value) | ✅ |
| [`PortfolioEW`](PortfolioEW.m) | Equally weighted portfolio (1/N), compatible with the MATLAB backtesting tools | ✅ |

### Backtesting and evaluation 🔁

| Function | What it does | Status |
|---|---|:---:|
| [`AssetReturnsBetweenDatesArray`](AssetReturnsBetweenDatesArray.m) | Return of each asset within each holding period | ✅ |
| [`Backtesting`](Backtesting.m) | Value of a portfolio over time | 🚧 |
| [`PortfolioConcentration`](PortfolioConcentration.m) | Concentration of a set of portfolio weights | 🚧 |
| [`PortfolioRiskReturnMetrics`](PortfolioRiskReturnMetrics.m) | Risk/return diagnostics for several portfolios | 🚧 |
