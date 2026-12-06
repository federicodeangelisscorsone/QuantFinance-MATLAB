function [CellRW] = HoldingWindows(t)
% "HoldingWindows" builds the holding-period timeranges between consecutive
% rebalancing dates:
%
%       CellRW{k} = (t(k), t(k+1)]
%
% The left end is open because the portfolio is rebalanced at the close of
% t(k): returns on t(k) belong to the previous period. The right end is
% closed, so t(k+1) is the last day of period k.
%
% INPUTS:
% > t = datetime vector of rebalancing dates, sorted in increasing order
%       (e.g. the window end dates t2 from "RollingWindow").
%
% OUTPUT:
% > CellRW = (numel(t)-1)-by-1 cell array of timerange objects, used to
%       index a timetable: TT(CellRW{k}, :).

arguments (Input)
    t datetime
end

arguments (Output)
    CellRW cell
end

% length of the datetime array
len = length(t);

% pre-allocation of the output
CellRW = cell(len-1,1);

for k=2:len
    t2 = t(k);
    t1 = t(k-1);
    CellRW{k-1,:} = timerange(t1,t2,"openleft");
end

end