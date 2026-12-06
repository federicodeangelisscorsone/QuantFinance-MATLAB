function PortfolioValue = CumulativeInvestment(Weights, SelectedReturns,Investment, plotMode)
% "CumulativeInvestment" computes the value of a portfolio over time, given
% a set of optimal weights and the asset returns in each holding period.
% It works with "AssetReturnsBetweenDatesArray" and with one of the
% portfolio optimization functions of this library.
%
% INPUTS:
% > Weights = T-by-n timetable of optimal weights (one row per rebalancing
%       date, n assets).
% > SelectedReturns = T-by-n timetable of asset returns within each holding
%       period (e.g. the output of "AssetReturnsBetweenDatesArray").
% > Investment = scalar, value of the initial investment.
% > plotMode = string. "ON" plots the portfolio value over time; any other
%       value gives no plot.
%
% OUTPUT:
% > PortfolioValue = T-by-1 timetable with the variable "Value": the value
%       of the portfolio at each date, Investment * cumprod(1 + portfolio
%       return).

arguments (Input)
    Weights {mustBeA(Weights, ["timetable","double"])}
    SelectedReturns {mustBeA(SelectedReturns, ["timetable","double"])}
    Investment (1,1) double 
    plotMode string
end
arguments (Output)
    PortfolioValue timetable
end

R    = SelectedReturns.Variables;          % T×n, industry returns in each holding period
% Portfolio results
PortfolioReturns = sum(Weights .* R, 2);             % T×1, portfolio return each month
% Computing the portfolio 
PortfolioValue = Investment.*cumprod(1 + PortfolioReturns); 
% Renaming the columns of the timetable
PortfolioValue.Properties.VariableNames = "Value";
PortfolioValue.Properties.DimensionNames{1} = 'Time';

switch plotMode
    case 'ON'
        plot(PortfolioValue.Time, PortfolioValue.Value, 'LineWidth', 1.5);
        grid on;
    otherwise
end