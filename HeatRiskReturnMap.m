function htmp = HeatRiskReturnMap(MetricsArray, NamesArray)
% "HeatRiskReturnMap" takes the risk/return metrics of several portfolios, 
% puts them in one table, and draws that table as a picture where every cell 
% is colored from red (worst) to green (best).
% Each column is judged on its own, against the best value in that column.
%
% INPUTS:
% > MetricsArray = 1xK cell array of "Metrics" tables, one per portfolio.
%   Each table is the output of "PortfolioRiskReturnMetrics.m" and must be
%   1xM, one column per metric (e.g. Mu Sigma SharpeRatio MaxDD InfoRatio VaR).
%   Colors follow the column NAMES, so the column order does not matter.
% > NamesArray = 1xK string array with the name of each strategy.
%
% OUTPUT:
% > htmp = Kx6 table with the metrics of each portfolio (rows = strategies).

arguments (Input)
    MetricsArray cell
    NamesArray string
end
arguments (Output)
    htmp table
end

% Stack the K one-row tables into a single Kx6 table
htmp = vertcat(MetricsArray{:});
htmp.Properties.RowNames = cellstr(NamesArray);

% Take the numbers and the labels out of the table
data = htmp{:,:};
rowLabels = htmp.Properties.RowNames;
colLabels = htmp.Properties.VariableNames;
[K, M] = size(data);

% For each column pick the benchmark (best value = green) and the worst
% value (red); every other cell is scored by how close it is to the best:
% score = 1 at the benchmark, 0 at the worst.
% The column is chosen by its name, so the column order does not matter.
score = nan(K, M);
for j = 1:M
    x = data(:, j);
    switch colLabels{j}
        case {'Mu', 'SharpeRatio', 'InfoRatio'}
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
            continue
    end
    score(:, j) = (x - worst) ./ (best - worst);
end

% Red -> yellow -> green colormap with 256 shades
red = [0.97, 0.41, 0.42];
yellow = [1.00, 0.92, 0.52];
green = [0.39, 0.75, 0.48];
cmap = interp1([0; 0.5; 1], [red; yellow; green], linspace(0, 1, 256));

% Turn each score into an RGB color (white if the score is missing)
rgb = ones(K, M, 3);
for i = 1:K
    for j = 1:M
        if ~isnan(score(i, j))
            rgb(i, j, :) = cmap(round(score(i, j) * 255) + 1, :);
        end
    end
end

% Size of each rectangle in pixels (change these to resize the cells)
cellW = 80;
cellH = 22;

% Figure sized to fit the grid exactly, plus margins for the labels
figure('Color', 'w', 'Units', 'pixels', ...
    'Position', [100, 100, M*cellW + 140, K*cellH + 60]);
axes('Units', 'pixels', 'Position', [120, 10, M*cellW, K*cellH]);

% Draw the colored grid
image(rgb);
hold on
set(gca, 'XTick', 1:M, 'XTickLabel', colLabels, 'YTick', 1:K, ...
    'YTickLabel', rowLabels, 'XAxisLocation', 'top', 'TickLength', [0 0], ...
    'TickLabelInterpreter', 'none', 'FontSize', 10);

% Draw the cell borders
for x = 0.5:1:M+0.5
    plot([x x], [0.5 K+0.5], 'k-');
end
for y = 0.5:1:K+0.5
    plot([0.5 M+0.5], [y y], 'k-');
end

% Write the value inside each cell ('-' if missing)
for i = 1:K
    for j = 1:M
        if isnan(data(i, j))
            str = '-';
        else
            str = sprintf('%.3f', data(i, j));
        end
        text(j, i, str, 'HorizontalAlignment', 'center', ...
            'FontSize', 10, 'FontWeight', 'bold');
    end
end
hold off

end