function Metrics = PortfolioRiskReturnMetrics(PortfolioValue)
% "PortfolioRiskReturnMetrics" computes risk/return diagnostics for one or
% more portfolios from their value (wealth) time series, one portfolio per
% column. Returns are simple returns per period (not annualized).
%
% INPUTS:
% > PortfolioValue = T-by-K timetable or matrix of portfolio values
%       (T dates, K portfolios).
%
% OUTPUT:
% > Metrics = struct with fields, each with one value per portfolio:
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
    Metrics struct
end

if istimetable(PortfolioValue)
    V = PortfolioValue.Variables;
    TimeNames = PortfolioValue.Properties.RowTimes;
else 
    V = PortfolioValue; 
end

% Rounding to p decimal places
p = 4;

% Average Mu and Standard Deviation of the portfolio returns
Mu = mean(tick2ret(V));
Sigma = std(tick2ret(V));
Metrics.Mu = Mu;
Metrics.Sigma = Sigma;

% Sharpe Ratio
SharpeRatio = round(Mu/Sigma,p);
Metrics.SharpeRatio = SharpeRatio;

% Max Drawdown
MaxDD = round(maxdrawdown(V),p);
Metrics.MaxDD = MaxDD;

% Information Ratio
Benchmark = 0.02;
[nrow,ncol] = size(tick2ret(V));
Benchmark = Benchmark.*ones(nrow,ncol);
InfoRatio = inforatio(tick2ret(V),Benchmark);
Metrics.InfoRatio = round(InfoRatio,p);

% Value-at-Risk
ConfLevel = 0.05;
VaR = valueAtRisk("empirical",0.95,InputData=tick2ret(V)');
Metrics.VaR = round(VaR,p);

end