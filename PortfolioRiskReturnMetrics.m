function Metrics = PortfolioRiskReturnMetrics(PortfolioValue)
% PortfolioRiskReturnMetrics computes risk/return diagnostics for multiple
% portfolios from their value (wealth) time series.
%
% INPUT 
% PortfolioValue = Its a timeseries of the value of a portfolio


arguments (Input)
    PortfolioValue {mustBeA(Values, ["timetable","double"])}
end

arguments (Output)
    Metrics struct
end

if istimetable(PortfolioValue)
    V = PortfolioValue.Variables;
    TimeNames = PortfolioValue.Properties.RowTimes;
else 
    V = PortfolioValue; 
end

% Average Mu and Standard Deviation of the portfolio returns
R = mean(tick2ret(V));
Sigma = std(tick2ret(V));
Metrics.R = R;
Metrics.Sigma = Sigma;

% Sharpe Ratio
SharpeRatio = R/Sigma;


end