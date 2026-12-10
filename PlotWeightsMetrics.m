function plt = PlotWeightsMetrics(WeightsMetricsArray, PortfolioNames)
% "PlotWeightsMetrics" create plots for 
%
% INPUTS:
% > WeightsMetricsArray = 
%
% OUTPUT:
% > plt = 

arguments (Input)
    WeightsMetricsArray cell
    PortfolioNames string
end
arguments (Output)
    plt cell
end

% Extracting Weights Metrics from the cell
for k = 1:length(PortfolioNames)
    tab = WeightsMetricsArray{k};
    GiniPlot(:,k) = tab.GiniIndex;
    CR(:,k) = tab.ConcentrationRatio;
    nHH(:,k) = tab.NormalizedHH;
    EucDis(:,k) = tab.ED;
end

% --- Making them as timetables
Time = tab.Properties.RowTimes; % extracting time from the timetable
GiniPlot = array2timetable(GiniPlot,'RowTimes',Time,'VariableNames',PortfolioNames);
CR = array2timetable(CR,'RowTimes',Time,'VariableNames',PortfolioNames);
nHH = array2timetable(nHH,'RowTimes',Time,'VariableNames',PortfolioNames);
EucDis = array2timetable(EucDis,'RowTimes',Time,'VariableNames',PortfolioNames);

% --- Plotting
Metrics = {GiniPlot, CR, nHH, EucDis};
Titles  = ["Gini index", "Concentration Ratio", ...
    "Normalised Herfindahl-Hirschman index", "Euclidean Distance"];
YLabels = ["Gini index", "Largest weight", "Normalised HH", ...
    "$\|w_t - w_{t-1}\|_2$"];

fig = figure;
tl  = tiledlayout(fig, 2, 2, "TileSpacing", "compact");
ax  = gobjects(1, length(Metrics));
for i = 1:length(Metrics)
    ax(i) = nexttile(tl);
    plot(ax(i), Time, Metrics{i}.Variables, "LineWidth", 1.2);
    title(ax(i), Titles(i));
    xlabel(ax(i), "Date");
    ylabel(ax(i), YLabels(i),"Interpreter","latex");
    grid(ax(i), "on");
end

% --- Single shared legend below the four plots
lg = legend(ax(1), PortfolioNames, "Interpreter", "latex", ...
            "Orientation", "horizontal","FontSize",12);
lg.Layout.Tile = "south";

plt = {fig, ax};

end