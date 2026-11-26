% FINANCIAL-TOOLS  Functions for financial data management, portfolio optimization and backtesting.
% Author: Federico De Angelis Scorsone
%
% Data management.
%   FittingData                      - Turns a stacked timetable into a wide one (one column per category), like "unstack".
%   CheckColumns                     - Checks that two timetables have the same variables and puts them in the same order.
%   RollingWindow                    - Timerange of "m" months starting from a date, ending at month-end.
%   HoldingWindows                   - Holding-period timeranges (t(k), t(k+1)] between rebalancing dates.
%
% Data quality and statistics.
%   BadData                          - Finds NaN, Inf and zero values and warns with their percentage.
%   OutliersManagement               - Detects and replaces outliers, reports their share before and after.
%   StationarityTests                - ADF, PP and KPSS stationarity tests on each column of a timetable.
%
% Portfolio construction.
%   PortfolioConvexReturnCombination - Mean-variance frontier with a convex combination of two return definitions (e.g. momentum and value).
%   PortfolioEW                      - Equally weighted portfolio (1/N), compatible with the MATLAB backtesting tools.
%
% Backtesting and evaluation.
%   AssetReturnsBetweenDatesArray    - Return of each asset within each holding period.
%   Backtesting                      - Value of a portfolio over time (work in progress).
%   PortfolioConcentration           - Concentration of a set of portfolio weights (work in progress).
%   PortfolioRiskReturnMetrics       - Risk/return diagnostics for several portfolios (work in progress).
%
% Type "help FunctionName" for the full documentation of each function.
