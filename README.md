# What is `QuantFinance`?
`QuantFinance` is a collection of functions I created (and use) for my own research. Certain problems regarding datasets, quantitative finance and portfolio selection can be generalized, meaning that once they are solved, the solutions can be reused.

The index below can also link to MATLAB built-in functions (marked 🔗) that I find useful and that fit the same workflow. Some functions in this folder need additional MathWorks toolboxes (Optimization, Financial, Econometrics or Risk Management Toolbox): the help text of each function says which ones.

*Disclaimer: MATLAB® is a registered trademark of The MathWorks, Inc. This project is an independent open-source library and is not affiliated with, endorsed, or sponsored by The MathWorks, Inc.*

## How I work on these functions

<p align="center">
  <img src="assets/workflow.svg" alt="Step 1: I write the function → Step 2: short review with AI → Step 3: I review the AI suggestions → Push / use in production" width="420">
</p>

Regarding step 2, I avoid having the AI generate the functions from scratch. AI tends to produce over-engineered code, so I prefer to write it myself and then use AI to run a logic check.

# Functions

The full documentation of each function is in its help text: type `help FunctionName` in MATLAB, or open the file. `help QuantFinance` prints this index.

✅ ready · 🚧 work in progress · 🔗 MATLAB built-in function (link to its documentation)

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

| Function | Objective | Constraints | Status |
|---|---|---|:---:|
| [`PortfolioEW`](PortfolioEW.m) | Equally weighted portfolio: $`x_i = 1/n`$ | none | ✅ |
| [`PortfolioMarkowitz`](PortfolioMarkowitz.m) | $`\min_x \; x^\top \Sigma x`$ for a target return $`\mu^\top x = \bar r_k`$ (point $`k`$ of a 10-point efficient frontier) | $`\mathbf{1}^\top x = 1`$, $`\;x_{\min} \le x_i \le x_{\max}`$ | ✅ |
| [`PortfolioMarkowitz2`](PortfolioMarkowitz2.m) | $`\max_x \; \mu^\top x - \lambda \, x^\top \Sigma x`$ (fixed risk aversion) | $`\mathbf{1}^\top x = 1`$, $`\;x_{\min} \le x_i \le x_{\max}`$ | ✅ |
| [`PortfolioConvexReturnCombination`](PortfolioConvexReturnCombination.m) | $`\min_x \; x^\top \Sigma x`$ for a target return $`m^\top x = \bar r_k`$, with $`m = \phi\,z(\mu) + (1-\phi)\,z(\bar f)`$ (e.g. momentum and value) | $`\mathbf{1}^\top x = 1`$, $`\;x_{\min} \le x_i \le x_{\max}`$ | ✅ |
| [`PortfolioConvexReturnCombination2`](PortfolioConvexReturnCombination2.m) | $`\max_x \; m^\top x - \lambda \, x^\top \Sigma x`$, with $`m = \phi\,z(\mu) + (1-\phi)\,z(\bar f)`$ | $`\mathbf{1}^\top x = 1`$, $`\;x_{\min} \le x_i \le x_{\max}`$ | ✅ |
| [`PortfolioMaxSharpe`](PortfolioMaxSharpe.m) | Maximum Sharpe ratio portfolio: $`\max_x \; (\mu^\top x - r_f) / \sqrt{x^\top \Sigma x}`$. Heavily based on the MATLAB function [`estimateMaxSharpeRatio`](https://it.mathworks.com/help/finance/portfolio.estimatemaxsharperatio.html) (Financial Toolbox) | $`\mathbf{1}^\top x = 1`$, $`\;x_i \ge 0`$ | ✅ |
| [`riskBudgetingPortfolio`](https://www.mathworks.com/help/finance/riskbudgetingportfolio.html) | Risk budgeting: weights such that each asset's share of portfolio risk equals its budget, $`x_i (\Sigma x)_i / (x^\top \Sigma x) = b_i`$ (equal budgets give risk parity) | $`\mathbf{1}^\top x = 1`$, $`\;x_i \ge 0`$ | 🔗 |

`riskBudgetingPortfolio` is a MATLAB function (Financial Toolbox), not mine. I list it because its structure (inputs, constraints, output weights) is similar to the functions I write, so it can be used in the same scripts.

$`x`$ = portfolio weights, $`\mu`$ and $`\Sigma`$ = sample mean and covariance of the asset returns (from `Prices`), $`\bar f`$ = sample mean of a second return definition (e.g. a financial ratio), $`z(\cdot)`$ = cross-sectional z-score across assets, $`\phi \in [0,1]`$ = mixing coefficient, $`\lambda > 0`$ = risk aversion, $`r_f`$ = risk-free rate, $`\bar r_k`$ = $`k`$-th of 10 target returns between the minimum-variance and the maximum-return portfolio, $`b_i`$ = risk budget of asset $`i`$.

### Backtesting and evaluation 🔁

| Function | What it does | Status |
|---|---|:---:|
| [`WeightsToTimetable`](WeightsToTimetable.m) | Turns the matrix of optimal weights into a timetable dated at the rebalancing dates, dropping the last set of weights (no future returns to test it on) | ✅ |
| [`FittingWeightsToPrices`](FittingWeightsToPrices.m) | Spreads the weights over the daily dates of the prices: each day carries the weights of the latest rebalance (piecewise-constant weights) | 🚧 |
| [`AssetReturnsBetweenDatesArray`](AssetReturnsBetweenDatesArray.m) | Return of each asset within each holding period | ✅ |
| [`CumulativeInvestment`](CumulativeInvestment.m) | Value of a portfolio over time from its weights and the asset returns in each holding period, with an optional plot | 🚧 |
| [`PortfolioWeightsMetrics`](PortfolioWeightsMetrics.m) | Concentration indices (Gini, CR, normalized HH, Hannah-Kay, Hall-Tideman) of the portfolio weights at each rebalancing date, and the Euclidean distance between consecutive weights (rebalancing) | ✅ |
| [`PlotWeightsMetrics`](PlotWeightsMetrics.m) | Plots the Gini index, concentration ratio, normalized HH and Euclidean distance of several portfolios over time (2-by-2 layout): one figure with the original values and one smoothed with a moving average | ✅ |
| [`PortfolioRiskReturnMetrics`](PortfolioRiskReturnMetrics.m) | Total return, mean return, CAGR, volatility, Sharpe ratio, maximum drawdown, information ratio and VaR from portfolio values | 🚧 |
| [`HeatRiskReturnMap`](HeatRiskReturnMap.m) | Heatmap table comparing the risk-return metrics of several portfolios; each metric is colored from best (green) to worst (red) | ✅ |
