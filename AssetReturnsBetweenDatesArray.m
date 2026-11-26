function [SelectedReturns] = AssetReturnsBetweenDatesArray(Prices,CellRW)
%   "AssetReturnsBetweenDatesArray" is a function that computes the returns
%   between a set of specific timeranges. This function is considered to be
%   working with the function "HoldingWindows" from the same library. The
%   intuition is computing the return within the holding period.
%   
%   INPUT 
%   Prices (Txn) = a timetable of prices each considered asset
%   CellRW (T2x1) = a cell array where each element is a timerange
%    
%   OUTPUT
%   SelectedReturns = a timetable with the returns between the     
%   timeranges of the cell array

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