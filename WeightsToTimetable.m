function Xoutput = WeightsToTimetable(Xinput,t,AssetNames)
% "WeightsToTimetable" converts the weights obtained from an optimization
% problem in a timetable, dated at the rebalancing dates. The last set of
% weights is dropped, since there are no future returns to test it on.
%
% INPUTS:
% > Xinput = T-by-N matrix of optimal weights (T rebalancing dates,
%       n assets); row k holds the weights computed at date t(k).
% > t = T-element datetime vector (row or column) of rebalancing dates,
%       in chronological order
% > AssetNames = 1-by-n string array of asset names, used as variable
%       names of the output (e.g. Prices.Properties.VariableNames).
%
% OUTPUT:
% > Xoutput = (T-1)-by-N timetable of weights, one row per rebalancing
%       date t(1),...,t(N-1). Same variable names as AssetNames.

arguments (Input)
    Xinput double
    t datetime
    AssetNames string
end

arguments (Output)
    Xoutput timetable
end

% Rebalancing dates without the last one, as a column vector
% (works whether t is a row or a column vector)
t_timetable = t(1:end-1);
t_timetable = t_timetable(:);

% We are excluding the last set of weights since we do not know the
% future returns to evaluate it
Xoutput = Xinput(1:end-1,:);

% The weights now become a timetable
Xoutput = array2timetable(Xoutput,'RowTimes',t_timetable,'VariableNames',AssetNames);

end