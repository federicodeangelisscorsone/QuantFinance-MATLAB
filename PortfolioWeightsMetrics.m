function Metrics = PortfolioWeightsMetrics(Weights)
% PortfolioWeightsMetrics computes concentration diagnostics on the weights
% produced by a portfolio optimization problem, one portfolio per row,
% using concentrationIndices (Risk Management Toolbox) with default options.
%
% INPUTS:
% > Weights = T-by-N timetable of portfolio weights (T rebalancing dates,
%       N assets). Weights must be nonnegative with at least one nonzero
%       entry per row.
%
% OUTPUT:
% > Metrics = struct with fields, each a 1-by-T vector (one value per date).
%       w_[i] denotes the weights sorted in ascending order.
%   > Gini = Gini coefficient
%   > CR   = Concentration ratio
%   > NormalizedHH   = Normalized Herfindahl-Hirschman index
%   > HK   = Hannah-Kay index
%   > HT   = Hall-Tideman index
%
%   For all indices, higher values = more concentrated portfolio.
%
% See also concentrationIndices.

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
% rounding to the P significant point on the right
p = 2;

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