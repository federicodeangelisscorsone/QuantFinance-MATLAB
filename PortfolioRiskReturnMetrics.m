function Metrics = PortfolioRiskReturnMetrics(PortfolioValue)
% "PortfolioRiskReturnMetrics" computes risk/return diagnostics for a
% single portfolio from its value (wealth) time series. Returns are simple
% returns per period (not annualized).
%
% INPUTS:
% > PortfolioValue = T-by-1 timetable or vector of portfolio values
%       (T dates, one portfolio).
%
% OUTPUT:
% > Metrics = 1-by-6 table, one column per metric (values rounded to 4
%   decimals):
%   > Mu          = average portfolio return per period.
%   > Sigma       = standard deviation of the portfolio returns per period.
%   > SharpeRatio = Mu / Sigma (no risk-free rate).
%   > MaxDD       = maximum drawdown: largest loss from an observed peak.
%   > InfoRatio   = information ratio relative to a benchmark of 2%
%                   (inflation).
%   > VaR         = Value-at-Risk of the portfolio returns at a 5% level.
%
% Some used functions comes from MATLAB® "Financial Toolbox" and "Risk
% Management Toolbox"

arguments (Input)
    PortfolioValue {mustBeA(PortfolioValue, ["timetable","double"])}
end

arguments (Output)
    Metrics table
end

if istimetable(PortfolioValue)
    V = PortfolioValue.Variables;
    TimeNames = PortfolioValue.Properties.RowTimes;
else 
    V = PortfolioValue; 
end

% Rounding to p decimal places
p = 4;

% Total Return
TotalReturn = V(end)/V(1) -1;
TotalReturn = round(TotalReturn,1);

% Average Mu and Standard Deviation of the portfolio returns
Mu = round(mean(tick2ret(V)),p);
Sigma = round(std(tick2ret(V)),p);

% CAGR
NumberOfCheckpoints = height(V);
CAGR = ((V(end)/V(1))^(1/NumberOfCheckpoints))-1;

% Sharpe Ratio
SharpeRatio = round(Mu/Sigma,p);

% Max Drawdown
MaxDD = round(maxdrawdown(V),p);

% Information Ratio
Benchmark = 0.02;
[nrow,ncol] = size(tick2ret(V));
Benchmark = Benchmark.*ones(nrow,ncol);
InfoRatio = inforatio(tick2ret(V),Benchmark);
InfoRatio = round(InfoRatio,p);

% Value-at-Risk
ConfLevel = 0.95;
VaR = valueAtRisk("empirical",ConfLevel,InputData=tick2ret(V)');
VaR = round(VaR,p);

Metrics = table(TotalReturn, Mu, CAGR, Sigma, SharpeRatio, MaxDD, InfoRatio, VaR, ...
    'VariableNames', {'TotalReturn','Mu', 'CAGR','Sigma','SharpeRatio','MaxDD','InfoRatio','VaR'});
end