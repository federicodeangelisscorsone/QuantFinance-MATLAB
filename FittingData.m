function [output1] = FittingData(timetable1,variable_of_interest,variable_fitted)
% "FittingData" turns a stacked timetable into a wide one: it extracts the
% values of "variable_fitted" and puts them in one column for each
% category of "variable_of_interest". Similar to the built-in function
% "unstack".
%
% INPUTS:
% > timetable1 = stacked timetable (one row per date and category).
% > variable_of_interest = string, name of the variable whose categories
%       become the columns (e.g. the industry or ticker).
% > variable_fitted = string, name of the variable whose values fill the
%       columns.
%
% OUTPUT:
% > output1 = wide timetable, one row per date and one column per category
%       of variable_of_interest.


arguments (Input)
    timetable1 timetable
    variable_of_interest string
    variable_fitted string
end

arguments (Output)
    output1 timetable
end

% extracting a subset of the data composed by the variable name and the
% selected variable
timetable1 = timetable1(:,[variable_of_interest,variable_fitted]);
timetable1 = convertvars(timetable1,variable_of_interest,"categorical");
% extracting the single name of the variables
tickers = unique(timetable1(:,variable_of_interest).Variables);
% creating and empty timetable
tmtbl = timetable(unique(timetable1.Properties.RowTimes));

for k = 1:length(tickers)
    var_single = timetable1(timetable1(:,variable_of_interest).Variables == tickers(k), :);
    var_single = sortrows(var_single,timetable1.Properties.DimensionNames{1});
    var_single = removevars(var_single, variable_of_interest);
    var_single.Properties.VariableNames(1) = string(tickers(k));
    tmtbl = synchronize(tmtbl, var_single);
end

% writing the output
output1 = tmtbl;

end