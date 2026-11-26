# What is `financial-tools`?
`financial-tools` is a collection of functions I created (and use) for my own projects. Certain problems regarding datasets and analysis can be generalized, meaning that once they are solved, the solutions can be reused.

## How I work on these functions

<p align="center">
  <img src="assets/workflow.svg" alt="Step 1: I write the function → Step 2: short review with AI → Step 3: I review the AI suggestions → Push / use in production" width="420">
</p>

Regarding step 2, I avoid having the AI generate the functions from scratch. AI tends to produce over-engineered code, so I prefer to write it myself and then use AI to run a logic check.

# Data-Management 🧮

### FittingData (MATLAB)
FittingData is a function that extracts from a stacked timetable a sub-timetable in which the content is given by "variable_fitted" and the columns are taken from "variable_of_interest". Similar to the built-in function unstack.

### CheckColumns (MATLAB)
CheckColumns is a function that checks that two timetables have the same variables (case-insensitive), e.g. the same industries in a returns timetable and in a fundamentals timetable.\
It returns both timetables with UPPERCASE variable names and the columns sorted in the same (alphabetical) order, and it stops with an error if the two sets of variables differ.

### RollingWindow (MATLAB)
RollingWindow is a function that, given a starting date "t1" and a number of months "m", returns the end date t2 = t1 + m months and the closed timerange [t1, t2].\
It is meant to select a window of data from a timetable, e.g. for estimation or backtesting.

### HoldingWindows (MATLAB)
HoldingWindows is a function that, given a vector of rebalancing dates t, returns a cell array of timeranges, one for each holding period (t(k), t(k+1)].\
The left end is open because the portfolio is rebalanced at the close of t(k), so each day belongs to one period only.\
It can be used with the end dates from "RollingWindow" to extract the out-of-sample returns of each period from a timetable: TT(CellRW{k},:).

### AssetReturnsBetweenDatesArray (MATLAB)
AssetReturnsBetweenDatesArray is a function that, given a timetable of prices and a cell array of timeranges (e.g. the output of "HoldingWindows"), computes the return of each asset within each timerange, from the first to the last price inside it.\
It returns a timetable with one row per timerange, dated at the last day of the period.

# Analysis ⌨️

### StationarityTests (MATLAB)
StationarityTests is a function that applies a collection of statistical tests to a timetable. If the timetable is a matrix, it considers each column as a single variable.\
An example of a timetable to which you can apply this function is the output of the "FittingData" function.

### BadData (MATLAB)
BadData is a function that checks for NaN, Inf and zero values in a timetable with a structure as the output of the function "FittingData" (see also the built-in function "unstack").\
It returns logical arrays marking where these values are and issues a warning for each type found, reporting the percentage of affected values.

### OutliersManagement (MATLAB)
OutliersManagement is a function that detects the outliers in a timetable and replaces them, using the built-in functions "isoutlier" and "filloutliers".\
The detection method (e.g. "median", "mean", "quartiles") and the fill method (e.g. "linear", "previous", "clip") are chosen by the user.\
Besides the cleaned timetable, it returns and prints the percentage of values flagged as outliers before and after the treatment, as a quick diagnostic.

# Portfolio optimization 📈

### PortfolioConvexReturnCombination (MATLAB)
PortfolioConvexReturnCombination is a function that computes the efficient frontier (20 points) of a mean-variance problem in which the expected return is a convex combination, with weight "phi", of two different definitions of return: e.g. a momentum signal (the mean of past returns) and a value signal (the mean of a fundamental ratio, such as CAEY or B/M).\
Risk is the variance of returns.\
The portfolio is long-only, invests between 99% and 100% of the wealth, and can impose a minimum investment in each asset ("phi" and the minimum investment must both be between 0 and 1).\
The second return definition must be in the same units as the returns of the first timetable (e.g. expected return per period).\
It uses the built-in solvers "quadprog" and "linprog" and returns the weights of each frontier portfolio.\
See the paper "Mixing Momentum and Value Strategies in Portfolio Optimization" (De Angelis Scorsone F., in preparation).

### PortfolioEW (MATLAB)
PortfolioEW is a function that returns the weights 1/N of an equally weighted portfolio of the N assets in a timetable of prices.\
Its inputs (current weights, prices) follow the rebalancing-function format of the "backtestStrategy" / "backtestEngine" tools of the MATLAB Financial Toolbox, so it can be used there directly.

# Work in progress 🚧

The following functions are work in progress: Backtesting, PortfolioConcentration and PortfolioRiskReturnMetrics.
