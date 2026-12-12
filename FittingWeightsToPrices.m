function Xoutput = FittingWeightsToPrices(Xinput,Prices)
% "FittingWeightsToPrices" spreads the optimal weights over the daily dates
% of Prices: each day carries the weights of the latest rebalance, until
% the next rebalancing date (piecewise-constant weights). It works with
% the output of "WeightsToTimetable" from the same library.
%
% INPUTS:
% > XInput = t-by-n timetable of optimal weights, one row per rebalancing
%       date (e.g. the output of "WeightsToTimetable").
% > Prices = T-by-n timetable of daily asset prices (T > t). Only its
%       dates are used.
%
% OUTPUT:
% > XOutput = timetable of daily weights on the dates of Prices, starting
%       from the first rebalancing date. Same variable names as XInput.

arguments (Input)
    Xinput timetable
    Prices timetable
end

arguments (Output)
    Xoutput timetable
end

Xoutput = retime(Xinput, Prices.Properties.RowTimes, 'previous');
Xoutput = rmmissing(Xoutput);

end
