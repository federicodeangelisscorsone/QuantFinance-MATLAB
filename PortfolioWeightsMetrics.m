function Metrics = PortfolioWeightsMetrics(Weights)
% "PortfolioWeightsMetrics" computes concentration diagnostics on the weights
% produced by a portfolio optimization problem, one portfolio per row,
% using concentrationIndices (Risk Management Toolbox) with default options.
%
% INPUTS:
% > Weights = T-by-N timetable or matrix of portfolio weights (T rebalancing
%       dates, N assets). Weights must be nonnegative with at least one
%       nonzero entry per row. They are normalized internally (w_i / sum(w)).
%
% OUTPUT:
% > Metrics = T-by-5 timetable (if Weights is a timetable, same row times)
%       or table (if Weights is a matrix), one row per rebalancing date.
%       All values are rounded to 4 decimal places.
%   > GiniIndex          = Gini coefficient. Range: 0 to 1 - 1/N.
%   > ConcentrationRatio = largest portfolio weight (CR with k = 1).
%                          Range: 1/N to 1.
%   > NormalizedHH       = Normalized Herfindahl-Hirschman index,
%                          (HH - 1/N) / (1 - 1/N), with HH = sum(w_i.^2).
%                          Range: 0 (equal weights) to 1 (single asset).
%   > HK                 = Hannah-Kay index with alpha = 0.5. Range: 1/N to 1.
%   > HT                 = Hall-Tideman index. Range: 1/N to 1.
%
%   For all indices, higher values = more concentrated portfolio.
%
% See the "concentrationIndices" function from MATLAB® for a deeper description.
% Some used functions comes from MATLAB® "Risk Management Toolbox"

arguments (Input)
    Weights {mustBeA(Weights, ["timetable","double"])}
end
arguments (Output)
    Metrics {mustBeA(Metrics, ["timetable","table"])}
end

% According to the input class we perform different operations
if istimetable(Weights)
    W = Weights.Variables;
    TimeNames = Weights.Properties.RowTimes;
else 
    W = Weights; 
end

% Number of rows (i.e. number of periods)
T = height(W);
% Number of assets
N = width(W);
% Rounding to p decimal places
p = 4;

% Compute concentration indices for each portfolio (one per rebalancing date)
for k = 1:T
    subset = W(k,:);
    ci = concentrationIndices(subset);
    GiniIndex(k,:) = round(ci.Gini,p);
    ConcentrationRatio(k,:)   = round(ci.CR,p);
    NormalizedHH(k,:)   = round((ci.HH-(1/N))/(1-(1/N)),p);
    HK(k,:)   = round(ci.HK,p);
    HT(k,:)   = round(ci.HT,p);
end

if istimetable(Weights)
    Metrics = timetable(TimeNames,GiniIndex,ConcentrationRatio,NormalizedHH,HK,HT);
else 
    Metrics = table(GiniIndex,ConcentrationRatio,NormalizedHH,HK,HT);
end


end