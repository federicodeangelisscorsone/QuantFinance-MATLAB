function X = PortfolioMaxSharpe(Prices, RiskFreeRate)
% PortfolioMaxSharpe  Long-only, fully invested maximum Sharpe ratio portfolio.
%
% INPUTS:
%   Prices       - T-by-n matrix (or timetable) of asset prices, oldest row first.
%   RiskFreeRate - scalar risk-free rate with the SAME periodicity as Prices
%                  (daily prices -> daily rate, monthly -> monthly, ...).
%
% OUTPUT:
%   X - n-by-1 vector of optimal portfolio weights.
%
% This function is heavily based on the MATLAB function
% "estimateMaxSharpeRatio" of the Portfolio object (Financial Toolbox):
% https://it.mathworks.com/help/finance/portfolio.estimatemaxsharperatio.html
% See also the MATLAB example:
% https://it.mathworks.com/help/finance/efficient-portfolio-that-maximizes-sharpe-ratio.html
% Requires Financial Toolbox and Optimization Toolbox.

arguments (Input)
    Prices {mustBeNonempty}
    RiskFreeRate (1,1) double {mustBeReal, mustBeFinite}
end
arguments (Output)
    X (:,1) double
end

p = Portfolio('RiskFreeRate', RiskFreeRate);
p = estimateAssetMoments(p, Prices, 'DataFormat', 'Prices'); % prices -> returns -> mean & covariance
p = setDefaultConstraints(p);                                % long-only, weights sum to 1

X = estimateMaxSharpeRatio(p);

fprintf('=== Optimization: Max Sharpe Ratio ===\n');
end