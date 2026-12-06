function [X] = PortfolioConvexReturnCombination(Prices,FinancialRatio,phi,MinInvestment,MaxInvestment,ReturnLevel)
% PortfolioConvexReturnCombination is a function that computes a long-only mean-variance
% efficient frontier in which the expected-return vector is a convex
% combination of two standardized return definitions:
%
%     M = phi * z(mean(return(Prices))) + (1 - phi) * z(mean(FinancialRatio))
%
%   where z(.) is the cross-sectional z-score across the n assets
%   (subtract the mean, divide by the standard deviation), so that the two
%   definitions are on the same scale before being mixed.
%
%    risk is the portfolio variance x'*Sigma*x, with Sigma the annualized
%   sample covariance of Prices returns (x252, daily data).
%
% For P = 10 target values of M*x, equally spaced between the
% minimum-variance portfolio and the maximum-M portfolio, it solves
%     min x'*Sigma*x   s.t.  M*x = target,  sum(x) = 1,
%                            MinInvestment <= x_i <= MaxInvestment.
% INPUTS:
% > Prices = T-by-n timetable of daily asset prices.
%       Used for both the first return definition (sample mean) and the
%       covariance matrix.
% > FinancialRatio = T-by-n timetable with the second return definition for the
%       same n assets, same column order. Its sample mean is used
%       (standardized, so it does not need to be in the same units as returns);
% > phi = is the coefficient of the convex combination between value
%       and momentum (between 0 and 1);
% > MinInvestment = it is the minimum investment in each asset [can be empty, default 0];
% > MaxInvestment = it is the maximum investment in each asset [can be empty, default 1];
% > ReturnLevel = it is the required return level (1 = minimum variance,
%       10 = maximum return);
%
% OUTPUTS:
% > X = n-by-1 vector of portfolio weights: the column ReturnLevel of the
%       10-point efficient frontier;
%
% Some used functions comes from "MATLAB® Optimization Toolbox"
% *See the paper "Mixing Momentum and Value Strategies in Portfolio
% Optimization" De Angelis Scorsone F.

arguments (Input)
    Prices timetable
    FinancialRatio timetable
    phi (1,1) double {mustBeBetween(phi,0,1)}
    MinInvestment double {mustBeScalarOrEmpty, mustBeBetween(MinInvestment,0,1)}
    MaxInvestment double {mustBeScalarOrEmpty, mustBeBetween(MaxInvestment,0,1)}
    ReturnLevel (1,1) {mustBeInteger, mustBeBetween(ReturnLevel,1,10)}
end

arguments (Output)
    X double
end

% ---- 0) some introductory variables ----
n = width(Prices); % number of assets
P = 10; % number of frontier points

% ---- 1) Default bounds and feasibility check ----
if isempty(MinInvestment), MinInvestment = 0; end % no minimum -> long-only
if isempty(MaxInvestment), MaxInvestment = 1; end % no maximum -> at most 100% in one asset
if n*MaxInvestment < 1 || n*MinInvestment > 1
    error('Bounds are incompatible with full investment: n*MaxInvestment must be >= 1 and n*MinInvestment <= 1.')
end

% ---- 2) Risk matrix H (annualized covariance) ----
rr = tick2ret(Prices);
rr = rr.Variables;
Sigma_rr = cov(rr).*252; % annualized (it does not change the frontier weights)
H = 2.*Sigma_rr;

% ---- 3) Mean return (first return definition) ----
mu_rr = mean(rr).*252; % annualized (no effect after the z-score)

% ---- 4) Mean financial ratio (second return definition) ----
mu_obj = FinancialRatio.Variables; % extract the variables
mu_obj = mean(mu_obj);

% ---- 5) Standardization and objective return vector M ----
z_rr  = (mu_rr  - mean(mu_rr)) ./ std(mu_rr);   % standardized mean returns
z_obj = (mu_obj - mean(mu_obj)) ./ std(mu_obj); % standardized financial ratio
M = phi.*z_rr+(1-phi).*z_obj; % convex combination

% ---- 6) Linear constraints ----
% Full investment constraint: sum(x) = 1
Aeq = ones(1,n);
beq = 1;
% Inequality constraints: none
AA = [];
C1 = [];
% upper bound for each asset
ub = ones(n,1).*MaxInvestment;
% lower bound for each asset
lb = ones(n,1).*MinInvestment;

% ---- 7) Linear term and solver options ----
f  = zeros(n,1); % no linear term: pure variance minimization
opts_quad = optimoptions('quadprog','Display','none','MaxIterations',1000);
opts_lin = optimoptions('linprog','Display','none');

% ---- 8) Feasible return range (min-risk point and max return) ----
x_sol = quadprog(H,f,AA,C1,Aeq,beq,lb,ub,[],opts_quad); % solving for the minimum variance portfolio
pi_min_feasible = M*x_sol; % M-level of the min-risk portfolio
[~,ret_max] = linprog(-M,AA,C1,Aeq,beq,lb,ub,opts_lin); % maximize M*x (it's negative since linprog is a minimizer)
pi_max_feasible = -ret_max;
pi_vec_M = linspace(pi_min_feasible,pi_max_feasible,P); % creating the array of target M-levels

% ---- 9) Frontier: minimum variance for each target M-level ----
X = NaN(n,P); % pre-allocation
Aeq_frontier = [Aeq; M]; % full investment and target M-level
for j = 1:P
    beq_frontier = [1;pi_vec_M(j)]; % for each target level...
    [X(:,j),fval,exitflag(j)] = quadprog(H,f,AA,C1,Aeq_frontier,beq_frontier,lb,ub,[],opts_quad); %...minimize the variance
end

% Optimization error warning
if any(exitflag ~= 1)
    warning('Some frontier points did not converge.');
end

% Extracting one Return Level from the optimal set of weights
X = X(:,ReturnLevel);

fprintf('=== Optimization: Convex Return Definition === \n');
fprintf('Optimization: %d/%d solutions\n', sum(exitflag==1), P);

end
