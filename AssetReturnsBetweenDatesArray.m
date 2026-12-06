function [SelectedReturns] = AssetReturnsBetweenDatesArray(Prices,CellRW)
% "AssetReturnsBetweenDatesArray" computes the return of each asset within
% each holding period, i.e. between the first and the last price available
% in each timerange. It works with the timeranges built by "HoldingWindows"
% from the same library.
%
% INPUTS:
% > Prices = T-by-n timetable of asset prices (T dates, n assets).
% > CellRW = K-by-1 cell array; each cell holds a timerange (one holding
%       period), e.g. the output of "HoldingWindows".
%
% OUTPUT:
% > SelectedReturns = K-by-n timetable of returns, one row per holding
%       period, computed as P(last day)/P(first day) - 1 and dated at the
%       last day of the period. Same variable names as Prices.

arguments (Input)
    Prices timetable
    CellRW cell
end

arguments (Output)
    SelectedReturns timetable
end

% number of timeranges
len = length(CellRW);

% pre-allocation 
TimeExtracted = NaT(1,len);

for k = 1:len
    %select the single time range
    ConsideredRange = CellRW{k};
    % extract the rows from the price timetable
    Subset = Prices(ConsideredRange,:);
    % computing the return within the holding period
    r(k,:) = (Subset{end,:}./Subset{1,:})-1;
    % saving the last datetime within the timerange
    TimeExtracted(k) = Subset.Properties.RowTimes(end);
end

SelectedReturns = array2timetable(r,"RowTimes",TimeExtracted,...
    "VariableNames",Prices.Properties.VariableNames);
end