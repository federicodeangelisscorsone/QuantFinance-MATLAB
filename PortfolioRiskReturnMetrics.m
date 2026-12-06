function Metrics = PortfolioRiskReturnMetrics(PortfolioValue)
% PortfolioRiskReturnMetrics computes risk/return diagnostics for multiple
% portfolios from their value (wealth) time series.
%
% INPUT 
% > PortfolioValue = a timeseries of the value of a portfolio. Can be a
% timetable or a double
%
% OUTPUT
% > Metrics = struct with fields, each a 1-by-T vector (one value per date).
%       w_[i] denotes the weights sorted in ascending order. 
%   > Mu = Avg. Portfolio Return
%   > Sigma = Avg. Portfolio Volatility
%   > SharpeRatio = Mu/Sigma
%   > MaxDD = Maximum potential loss from observed peak
%   > InfoRatio = computes the information ratio for each asset relative to
%   the Benchmark. Benchmark is set as 2% (inflation)
%   > Value-at-Risk = Value-at-Risk of Portfolio returns at a 5% level
%
% Some used functions comes from "MATLAB® Financial Toolbox" and "Risk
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

% ===== MATLAB TOOLBOX CHECK ====
% assert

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
VaR = valueAtRisk("empirical",ConfLevel,InputData=tick2ret(V));
Metrics.VaR = VaR;

end