function PortfolioValue = CumulativeInvestment(Weights, SelectedReturns,Investment, plotMode)
% "CumulativeInvestment" is a function that, given a set of optimal weights
% and returns, it computes the value dynamics of a portfolio. Refer to the
% functions: "AssetReturnsBetweenDatesArray" and one of the Portfolio
% Optimization function from "QuantFinance-MATLAB"
%
% INPUTS:
% > Weights = a timetable of optimal weights
% > SelectedReturns = a timetable with the returns between previously chosesn      
%   timeranges 
% > Investment = a scalar representing the value of the initial investment
% > plotMode = a string. When 'True' it plot the PortfolioValue over time,
%            otherwise it goes silent
%
% OUTPUT:
% > PortfolioValue = a timetable with the values of the portfolio over time

arguments (Input)
    Weights {mustBeA(Weights, ["timetable","double"])}
    SelectedReturns {mustBeA(SelectedReturns, ["timetable","double"])}
    Investment (1,1) double 
    plotMode logical
end
arguments (Output)
    PortfolioValue timetable
end

R    = SelectedReturns.Variables;          % T×n, industry returns in each holding period
% Portfolio results
PortfolioReturns = sum(Weights .* R, 2);             % T×1, portfolio return each month
% Computing the portfolio 
PortfolioValue = investment.*cumprod(1 + PortfolioReturns); 
% Renaming the columns of the timetable
PortfolioValue.Properties.VariableNames = "Value";
PortfolioValue.Properties.DimensionNames{1} = 'Time';

switch plotMode
    case 'True'
        plot(PortfolioValue.Time, PortfolioValue.Value, 'LineWidth', 1.5);
        xlabel('Date');
        ylabel('Portfolio Value');
        title('Cumulative Portfolio Value');
        grid on;
end