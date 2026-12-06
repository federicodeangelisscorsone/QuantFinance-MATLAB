function [out_timetable,perc_before,perc_after] = OutliersManagement(timetable1, findmethod, fillmethod)
% "OutliersManagement" detects the outliers in a timetable and replaces
% them, using the built-in functions "isoutlier" and "filloutliers". The
% detection and fill methods are chosen by the user. It also prints the
% share of values flagged as outliers before and after the treatment.
%
% INPUTS:
% > timetable1 = timetable of numeric data.
% > findmethod = string, detection method of "isoutlier" (e.g. "median",
%       "quartiles", "grubbs").
% > fillmethod = string, fill method of "filloutliers" (e.g. "linear",
%       "clip", "center").
%
% OUTPUT:
% > out_timetable = timetable1 with the outliers replaced.
% > perc_before = share (%) of values flagged as outliers before the
%       treatment.
% > perc_after = share (%) of values flagged as outliers after the
%       treatment.

arguments (Input)
    timetable1 timetable
    findmethod string
    fillmethod string
end

arguments (Output)
    out_timetable timetable
    perc_before double
    perc_after double
end

% Check the number of supposed outliers before the treatment
nBefore = nnz(isoutlier(timetable1, findmethod));
perc_before = nBefore/numel(timetable1)*100;

%fill the outliers
out_timetable = filloutliers(timetable1,fillmethod,findmethod);

% Check the number of supposed outliers after the treatment
nAfter = nnz(isoutlier(out_timetable, findmethod));
perc_after = nAfter/numel(out_timetable)*100;
fprintf("Outliers before treatment: %.2f%% | Outliers after treatment: %.2f%%\n", ...
    perc_before, perc_after)
