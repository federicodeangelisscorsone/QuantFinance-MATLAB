function PortfolioValue = CumulativeInvestment(Weights, SelectedReturns,)
% "CumulativeInvestment" is a function that 
%
% INPUTS:
% > 
%
% OUTPUT:
% > 
%
%

arguments (Input)
    Weights {mustBeA(Weights, ["timetable","double"])}
    SelectedReturns
end
arguments (Output)
    PortfolioValue timetable
end

R    = SelectedReturns.Variables;          % T×n, industry returns in each holding period
% Portfolio results
PF_convex = sum(Weights .* R, 2);             % T×1, portfolio return each month

PortfolioValue

switch 

end