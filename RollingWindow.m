function [rw,t2] = RollingWindow(t1,m)
% "RollingWindow" computes a timerange of m months that starts at the date
% t1 and ends at the end of the month of t1 + m months.
%
% INPUTS:
% > t1 = datetime, start of the window.
% > m = scalar, length of the window in months.
%
% OUTPUT:
% > rw = timerange from t1 to t2, both ends included ("closed").
% > t2 = datetime, end of the window: dateshift(t1 + calmonths(m), "end",
%       "month").

arguments (Input)
    t1 datetime
    m (1,1) double
end

arguments (Output)
    rw timerange
    t2 datetime
end

% final datetime: we take the ending of the month as reference
t2=dateshift(t1+calmonths(m),"end","month");
% time range
rw = timerange(t1,t2,"closed");

end