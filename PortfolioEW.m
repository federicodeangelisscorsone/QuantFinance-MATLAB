function [X] = PortfolioEW(Prices)
% "PortfolioEW" computes the weights of an equally weighted (1/N)
% portfolio. While the EW portfolio is a naive one, having this function
% improves readability inside long scripts.
%
% INPUTS:
% > Prices = T-by-N timetable of prices (dates on the rows, N assets on the
%       columns).
%
% OUTPUT:
% > X = 1-by-N vector of weights, each equal to 1/N.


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