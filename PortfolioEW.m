function [X] = PortfolioEW(current_weights,Prices)
% "PortfolioEW" is a function that computes the weights of an equally
% weighted portfolio.
% While the EW portfolio is a naive one, having this function can improve readability
% while put inside long scripts.
%
% INPUT
% current_weights = Current portfolio weights before rebalancing (can be
% left empty)
% Prices = a timetable with prices for each time (on the rows) and
%          assets (on the columns). Assets are N.
% OUTPUT
% X = an array with weights 1/N
%
% >>This function is compatibile with the Backtester tool provided by the
% MATLAB Financial Toolbox

arguments (Input)
    current_weights double
    Prices timetable
end

arguments (Output)
    X double
end

% Number of assets
n = width(Prices);
% Optimal weights
X = ones(1,n)./n;

fprintf('=== Optimization: Equally Weighted Portfolio computed === \n');

end