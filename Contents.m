% QUANTFINANCE  Functions for financial data management, portfolio optimization and backtesting.
% Author: Federico De Angelis Scorsone
%
% Data management.
%   FittingData                       - Turns a stacked timetable into a wide one (one column per category), like "unstack".
%   CheckColumns                      - Checks that two timetables have the same variables and puts them in the same order.
%   RollingWindow                     - Timerange of "m" months starting from a date, ending at month-end.
%   HoldingWindows                    - Holding-period timeranges (t(k), t(k+1)] between rebalancing dates.
%
% Data quality and statistics.
%   BadData                           - Finds NaN, Inf and zero values and warns with their percentage.
%   OutliersManagement                - Detects and replaces outliers, reports their share before and after.
%   StationarityTests                 - ADF, PP and KPSS stationarity tests on each column of a timetable.
%
% Portfolio construction.
%   PortfolioEW                       - Equally weighted portfolio (1/N).
%   PortfolioMarkowitz                - Point of the mean-variance efficient frontier (minimum variance for a target return).
%   PortfolioMarkowitz2               - Mean-variance portfolio with a fixed risk aversion (max mu'x - lambda x'Sigma x).
%   PortfolioConvexReturnCombination  - Efficient-frontier point with a convex combination of two return definitions (e.g. momentum and value).
%   PortfolioConvexReturnCombination2 - Fixed risk-aversion portfolio with a convex combination of two return definitions.
%   PortfolioMaxSharpe                - Long-only, fully invested maximum Sharpe ratio portfolio (based on MATLAB estimateMaxSharpeRatio).
%
% Backtesting and evaluation.
%   WeightsToTimetable                - Matrix of optimal weights to a timetable dated at the rebalancing dates (last set dropped).
%   FittingWeightsToPrices            - Spreads the weights over the daily dates of the prices (piecewise constant, work in progress).
%   AssetReturnsBetweenDatesArray    - Return of each asset within each holding period.
%   CumulativeInvestment              - Value of a portfolio over time from weights and holding-period returns (work in progress).
%   PortfolioWeightsMetrics           - Concentration indices of the portfolio weights and Euclidean distance between consecutive weights.
%   PlotWeightsMetrics                - Plots the weights metrics of several portfolios over time (original and smoothed).
%   PortfolioRiskReturnMetrics        - Total return, mean, CAGR, volatility, Sharpe, max drawdown, information ratio and VaR from portfolio values (work in progress).
%   HeatRiskReturnMap                 - Heatmap table comparing the risk-return metrics of several portfolios (green = best, red = worst).
%
% Type "help FunctionName" for the full documentation of each function.
