function [X] = PortfolioEW(Prices)
% "PortfolioEW" is a function that computes the weights of an equally
% weighted portfolio.
% While the EW portfolio is a naive one, having this function can improve readability
% while put inside long scripts.
%
% INPUT
% > Prices = a timetable with prices for each time (on the rows) and
%          assets (on the columns). Assets are N.
% OUTPUT
% > X = an array with weights 1/N


arguments (Input)
    Prices timetable
end

arguments (Output)
    X double
end

% Number of assets
n = width(Prices);
% Optimal weights
X = ones(1,n)./n;

fprintf('=== Equally Weighted Portfolio computed === \n');

end