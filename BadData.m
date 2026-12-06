function [NaN_values,Inf_values,Zero_values] = BadData(timetable1)
% "BadData" checks for NaN, Inf and zero values in a timetable with the
% structure of the output of "FittingData" (see also the built-in function
% "unstack"). It returns logical arrays marking where these values are and
% issues a warning with the density (%) of each type found.
%
% INPUTS:
% > timetable1 = T-by-n timetable of numeric data.
%
% OUTPUT:
% > NaN_values  = T-by-n logical array, true where the value is NaN.
% > Inf_values  = T-by-n logical array, true where the value is Inf.
% > Zero_values = T-by-n logical array, true where the value is zero.

arguments (Input)
    timetable1 timetable
end

arguments (Output)
    NaN_values logical
    Inf_values logical
    Zero_values logical
end

% Extracting variables from the timetable 
data = timetable1.Variables;

% Check whether there are NaN values in the timetable
NaN_values = isnan(data); % it gives 1 if the value is NaN
% a warning whether there are NaN
if any(NaN_values,"all")
    NaN_density = nnz(NaN_values)/numel(NaN_values).*100;
    warning("BadData:NaNValues", "There are NaN values. Density: %.2f%%", NaN_density);
end

% Check whether there are Inf values in the timetable
Inf_values = isinf(data); % it gives 1 if the value is Inf
% a warning whether there are Inf
if any(Inf_values,"all")
    Inf_density = nnz(Inf_values)/numel(Inf_values).*100;
    warning("BadData:InfValues","There are Inf values. Density: %.2f%%", Inf_density);
end

% check whether there are zeros values in the timetable
Zero_values = (data==0);
% a warning whether there are zeros 
if any(Zero_values,"all")
    Zero_density = nnz(Zero_values)/numel(Zero_values).*100;
    warning("BadData:ZeroValues","There are zero values. Density: %.2f%%", Zero_density);
end