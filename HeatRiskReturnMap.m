function htmp = HeatRiskReturnMap(MetricsArray, PortfolioNames)
% "HeatRiskReturnMap" builds a colored table (heatmap) of the
% "Portfolio Risk Return Metrics" for different portfolios.
% Each column is colored on its own scale: green = best, red = worst.
%
% INPUTS:
% > MetricsArray = 1xK cell array of "Metrics" tables, one per portfolio.
%   Each table is the output of "PortfolioRiskReturnMetrics.m" and must be
%   1xM, one column per metric (e.g. Mu Sigma SharpeRatio MaxDD InfoRatio VaR).
%   Colors follow the column NAMES, so the column order does not matter.
% > PortfolioNames = 1xK string array with the name of each strategy.
%   Names are read as LaTeX, e.g. "Convex Return $\phi=0.5$" (use double quotes).
%
% OUTPUT:
% > htmp = KxM table with the metrics of each portfolio (rows = strategies).

arguments (Input)
    MetricsArray cell
    PortfolioNames string
end
arguments (Output)
    htmp table
end

% --- Creating the table with all the results as output
% Stack the K one-row tables into a single KxM table
htmp = vertcat(MetricsArray{:}); % from a cell array to a single table
htmp.Properties.RowNames = cellstr(PortfolioNames); % name of each row of the table

% --- Extracting values out of a table
data = htmp{:,:}; % Extracting the contents of the table
rowLabels = htmp.Properties.RowNames; % extracting the rows (names of the portfolios) from the table
colLabels = htmp.Properties.VariableNames; % extracting the columns (risk return metrics) of the table
[NumberOfPortfolios, NumberOfMetrics] = size(data); % number of portfolios and metrics

% --- Creating the benchmark for each metric
% For each column pick the benchmark (best value = green) and the worst
% value (red); every other cell is scored by how close it is to the best:
% score = 1 at the benchmark, 0 at the worst.
% The column is chosen by its name, so the column order does not matter.

% Pre-allocation of the scores
score = nan(NumberOfPortfolios, NumberOfMetrics);
% For each metric
for j = 1:NumberOfMetrics
    % We extract the metric j for every portfolio
    x = data(:, j);
    switch colLabels{j}
        case {'TotalReturn', 'Mu', 'CAGR', 'SharpeRatio','InfoRatio'}
            % Higher is better: the maximum is the benchmark
            best = max(x);
            worst = min(x);
        case 'Sigma'
            % Lower is better: the minimum is the benchmark
            best = min(x);
            worst = max(x);
        case {'MaxDD', 'VaR'}
            % Smallest loss is better: the value closest to zero is the
            % benchmark (works whether losses are stored as + or -)
            x = abs(x);
            best = min(x);
            worst = max(x);
        otherwise
            % Unknown metric: leave the column white
            continue % "continue" skips the rest of this iteration and goes to the next column
    end
    % We are assigning a score to each element of column j
    % (it's a column-wise operation)
    score(:, j) = (x - worst) ./ (best - worst);
end

% --- Creating 256 shades for a colormap
shades = 256;
red = [0.97, 0.41, 0.42]; % Normalized RGB value for RED
yellow = [1.00, 0.92, 0.52]; % Normalized RGB value for YELLOW
green = [0.39, 0.75, 0.48]; % Normalized RGB value for GREEN
% This creates a 256x3 matrix with combinations of RGB colors.
% As a result, we have that the first row is the RGB color combination for
% RED, while the last row is for GREEN
cmap = interp1([0; 0.5; 1], [red; yellow; green], linspace(0, 1, shades));

% --- Turn each score into an RGB color (white if the score is missing)
% The intuition is that we are creating a collection of rectangles with the
% color bound to the respective level of score
rgb = ones(NumberOfPortfolios, NumberOfMetrics, 3); % Pre-allocation
% We are creating a 3D-Array. Sheet1 holds the red amount of each cell,
% Sheet2 holds the green amount and Sheet3 the blue amount
for i = 1:NumberOfPortfolios % For each portfolio
    for j = 1:NumberOfMetrics % For each metric
        if ~isnan(score(i, j))
            rgb(i, j, :) = cmap(round(score(i, j) * 255) + 1, :);
        end
    end
end

% Size of each rectangle in pixels (change these to resize the cells)
cellW = 80; % cell width
cellH = 22; % cell height

% Create the figure and the axes (final size is fixed below, after the
% labels are drawn and MATLAB knows how much space they need)
fig = figure('Color', 'w', 'Units', 'pixels');
% We are creating the borders of the heatmap
ax = axes('Units', 'pixels', 'Position', [10, 10, NumberOfMetrics*cellW, NumberOfPortfolios*cellH]);

% --- Creating a grid with colors
% We are filling the empty background with colors.
% image displays the data in array C as an image. The array C can be a 3-D array of RGB triplets
image(rgb); % 
hold on

% TeX names for the column headers (display only: colLabels stays unchanged
% because the switch and pctCols use the original names).
% \newline puts the header on two lines.
colDisplay = colLabels; % start from the original names
for j = 1:NumberOfMetrics
    switch colLabels{j}
        case 'TotalReturn', colDisplay{j} = 'Total\newlineReturn';
        case 'Mu',          colDisplay{j} = '\mu';
        case 'Sigma',       colDisplay{j} = '\sigma';
        case 'SharpeRatio', colDisplay{j} = 'Sharpe\newlineRatio';
        case 'MaxDD',       colDisplay{j} = 'Max\newlineDD';
        case 'InfoRatio',   colDisplay{j} = 'Info\newlineRatio';
    end
end

% Labels: column names on top, strategy names on the left.
% Labels are read as LaTeX, so NamesArray can contain e.g. "$ math stuff here$"
% this is useful for setting properties of a graphic object. The goal is to
% modify the "ax" object created before.
set(ax, 'XTick', 1:NumberOfMetrics, 'XTickLabel', colDisplay, 'YTick', 1:NumberOfPortfolios, ...
    'YTickLabel', rowLabels, 'XAxisLocation', 'top', 'TickLength', [0 0], ...
    'FontSize', 12, 'XTickLabelRotation', 0);
ax.YAxis.TickLabelInterpreter = 'latex'; % strategy names: LaTeX (e.g. $\phi=0$)
ax.XAxis.TickLabelInterpreter = 'tex';   % metric names: TeX (allows \newline)

% Measure the space taken by the labels and resize so nothing is cut off
drawnow;                              % let MATLAB draw and measure the labels
pad = ax.TightInset;                  % [left bottom right top] label space
ax.Position = [pad(1) + 10, 10, NumberOfMetrics*cellW, NumberOfPortfolios*cellH];
fig.Position(3:4) = [pad(1) + NumberOfMetrics*cellW + 20, pad(4) + NumberOfPortfolios*cellH + 20];

% Draw the cell borders
for x = 0.5:1:NumberOfMetrics+0.5
    plot([x x], [0.5 NumberOfPortfolios+0.5], 'k-');
end
for y = 0.5:1:NumberOfPortfolios+0.5
    plot([0.5 NumberOfMetrics+0.5], [y y], 'k-');
end

% Metrics shown as percentages (stored as decimals: 0.05 -> 5.000%)
pctCols = {'Mu','CAGR', 'Sigma', 'MaxDD', 'VaR'};
totretCols = {'TotalReturn'};

% Write the value inside each cell ('-' if missing)
for i = 1:NumberOfPortfolios % for each portfolio
    for j = 1:NumberOfMetrics % for each metric
        % we write a "-" in case it is empty
        if isnan(data(i, j))
            str = '-';
        elseif ismember(colLabels{j}, pctCols) % we select the ones with the percentage
            str = sprintf('%.3f%%', 100 * data(i, j));   % percentage. HERE it multiplies by 100
        elseif ismember(colLabels{j}, totretCols) % This is for the Total Return
            str = sprintf('%.0f%%', 100 * data(i, j));
        else
            str = sprintf('%.3f', data(i, j));            % plain number
        end
        % this is the code that actually writes on top of colored rectangles 
        text(j, i, str, 'HorizontalAlignment', 'center', ...
            'FontSize', 10, 'FontWeight', 'bold'); % "j,i" are the x,y of the position
    end
end

hold off

end