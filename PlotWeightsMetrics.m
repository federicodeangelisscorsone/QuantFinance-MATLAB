function plt = PlotWeightsMetrics(WeightsMetricsArray, PortfolioNames, SmoothWindow)
% PlotWeightsMetrics plots, in a 2-by-2 layout, the time series of four
% weight diagnostics computed by PortfolioWeightsMetrics, comparing several
% portfolios: Gini index, Concentration Ratio, Normalised
% Herfindahl-Hirschman index and Euclidean Distance.
% Two figures are created: one with the original values and one with
% values smoothed by a centred moving average (for display only).
%
% INPUTS:
% > WeightsMetricsArray = 1-by-P cell array. Each cell holds the T-by-6
%       timetable returned by PortfolioWeightsMetrics for one portfolio.
%       All timetables must share the same row times.
% > PortfolioNames      = 1-by-P string array of portfolio names, in the
%       same order as WeightsMetricsArray. Interpreted as LaTeX.
% > SmoothWindow        = (optional) moving-average window length, in
%       number of observations. Default: 5.
%
% OUTPUT:
% > plt = 1-by-2 cell array {figs, ax}:
%       figs = 1-by-2 figure handles (1 = original, 2 = smoothed);
%       ax   = 2-by-4 axes handles (rows: figure; columns: Gini, CR,
%              Normalised HH, ED).

arguments (Input)
    WeightsMetricsArray cell
    PortfolioNames string
    SmoothWindow (1,1) double {mustBeInteger, mustBePositive} = 5
end
arguments (Output)
    plt cell
end

P = numel(PortfolioNames);
assert(numel(WeightsMetricsArray) == P, ...
    "WeightsMetricsArray and PortfolioNames must have the same length.");

% Extracting Weights Metrics from the cell
Time = WeightsMetricsArray{1}.Properties.RowTimes;
[GiniPlot, CR, nHH, EucDis] = deal(NaN(numel(Time), P));
for k = 1:P
    tab = WeightsMetricsArray{k};
    assert(isequal(tab.Properties.RowTimes, Time), ...
        "All timetables must have the same row times.");
    GiniPlot(:,k) = tab.GiniIndex;
    CR(:,k)       = tab.ConcentrationRatio;
    nHH(:,k)      = tab.NormalizedHH;
    EucDis(:,k)   = tab.ED;
end

% --- Making them as timetables
GiniPlot = array2timetable(GiniPlot,'RowTimes',Time,'VariableNames',PortfolioNames);
CR       = array2timetable(CR,'RowTimes',Time,'VariableNames',PortfolioNames);
nHH      = array2timetable(nHH,'RowTimes',Time,'VariableNames',PortfolioNames);
EucDis   = array2timetable(EucDis,'RowTimes',Time,'VariableNames',PortfolioNames);

% --- Smoothed timetables (centred moving average, only for plotting)
Metrics   = {GiniPlot, CR, nHH, EucDis};
MetricsSm = Metrics;
for i = 1:4
    MetricsSm{i}.Variables = smoothdata(Metrics{i}.Variables, "movmean", SmoothWindow);
end

% --- Plot settings
Data      = {Metrics, MetricsSm};
FigTitles = ["Portfolio weights metrics", ...
             "Portfolio weights metrics (moving average, " + SmoothWindow + " obs.)"];
Titles    = ["Gini index", "Concentration Ratio", ...
             "Normalised Herfindahl-Hirschman index", "Euclidean Distance"];
YLabels   = ["Gini index", "Largest weight", "Normalised HH", ...
             "$\|w_t - w_{t-1}\|_2$"];

% --- Plotting: figure 1 = original values, figure 2 = smoothed values
figs = gobjects(1, 2);
ax   = gobjects(2, 4);
for f = 1:2
    figs(f) = figure;
    tl = tiledlayout(figs(f), 2, 2, "TileSpacing", "compact");
    title(tl, FigTitles(f));

    for i = 1:4
        ax(f,i) = nexttile(tl);
        plot(ax(f,i), Time, Data{f}{i}.Variables, "LineWidth", 1.2);
        title(ax(f,i), Titles(i));
        xlabel(ax(f,i), "Date");
        ylabel(ax(f,i), YLabels(i), "Interpreter", "latex");
        grid(ax(f,i), "on");
    end

    % Single shared legend below the four plots
    lg = legend(ax(f,1), PortfolioNames, "Interpreter", "latex", ...
                "Orientation", "horizontal", "FontSize", 12);
    lg.Layout.Tile = "south";
end

plt = {figs, ax};

end