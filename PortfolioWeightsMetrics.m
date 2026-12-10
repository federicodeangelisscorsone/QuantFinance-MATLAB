function Metrics = PortfolioWeightsMetrics(Weights)
% PortfolioWeightsMetrics computes concentration and rebalancing diagnostics
% on the weights produced by a portfolio optimization problem, one portfolio
% per row. Concentration indices come from concentrationIndices (Risk
% Management Toolbox) with default options (CR with k = 1, HK with alpha = 0.5).
%
% INPUTS:
% > Weights = T-by-N timetable or numeric matrix of portfolio weights
%       (T rebalancing dates, N >= 2 assets). Weights must be nonnegative.
%
% OUTPUT:
% > Metrics = T-by-6 timetable (if Weights is a timetable, same row times)
%       or table (if Weights is a matrix), one row per rebalancing date:
%
%   Concentration indices (higher = more concentrated portfolio):
%   > GiniIndex          = Gini coefficient. Range: 0 to 1 - 1/N.
%   > ConcentrationRatio = Largest portfolio weight (CR with k = 1).
%                          Range: 1/N to 1.
%   > NormalizedHH       = Normalized Herfindahl-Hirschman index,
%                          (HH - 1/N) / (1 - 1/N), with HH = sum(w_i.^2).
%                          Range: 0 (equal weights) to 1 (single asset).
%   > HK                 = Hannah-Kay index with alpha = 0.5.
%                          Range: 1/N to 1.
%   > HT                 = Hall-Tideman index. Range: 1/N to 1.
%
%   Rebalancing measure (not a concentration index):
%   > ED                 = Euclidean distance between consecutive weight
%                          vectors, ||w_t - w_{t-1}||_2. Range: 0 (no
%                          change) to sqrt(2) (full switch between two
%                          assets). First row is NaN.
%
% See the "concentrationIndices" function from MATLAB® for the exact
% definitions of each index.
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

% Checking some conditions for the correct output
mustBeNonnegative(W); % weights are strictly positive
assert(N>=2, "At least 2 assets are required");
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

% Computing the Euclidean Distance
ED(1) = NaN(1,1);
for k = 2:T
    ED(k,:) = round(sqrt(sum((W(k,:) - W(k-1,:)).^2)),p);
end

if istimetable(Weights)
    Metrics = timetable(TimeNames,GiniIndex,ConcentrationRatio,NormalizedHH,ED,HK,HT);
else 
    Metrics = table(GiniIndex,ConcentrationRatio,NormalizedHH,ED,HK,HT);
end


end