function [X] = PortfolioConvexReturnCombination2(Prices,FinancialRatio,phi,MinInvestment,MaxInvestment,RiskAversion)
% "PortfolioConvexReturnCombination2" computes a long-only Markowitz
% portfolio with a fixed risk-aversion coefficient, in which the
% expected-return vector is a convex combination of two return definitions:
%
%     M = phi * mean(return(Prices)) + (1 - phi) * mean(FinancialRatio)
%
% Risk is the portfolio variance x'*Sigma*x, with Sigma the sample
% covariance of Prices returns. It solves
%
%     max M*x - lambda * x'*Sigma*x   s.t.  sum(x) = 1,
%                                           MinInvestment <= x_i <= MaxInvestment
%
% which, since quadprog is a minimizer, is written as
%     min 0.5*x'*(2*lambda*Sigma)*x - M*x
%
% INPUTS:
% > Prices = T-by-n timetable of daily asset prices. Used for both the
%       first return definition (sample mean) and the covariance matrix.
% > FinancialRatio = T-by-n timetable with the second return definition for
%       the same n assets, same column order. Its sample mean is used.
%       Must be in the same units as the returns of Prices (e.g. expected
%       return per period).
% > phi = coefficient of the convex combination between momentum and value
%       (between 0 and 1).
% > MinInvestment = minimum investment in each asset [can be empty,
%       default 0].
% > MaxInvestment = maximum investment in each asset [can be empty,
%       default 1].
% > RiskAversion = risk-aversion coefficient lambda (higher lambda -> less
%       risky portfolio).
%
% OUTPUT:
% > X = n-by-1 vector of optimal portfolio weights.
%
% See the paper "Mixing Momentum and Value Strategies in Portfolio
% Optimization", De Angelis Scorsone F.
% Some used functions comes from MATLAB® "Optimization Toolbox" and
% "Financial Toolbox"
arguments (Input)
    Prices timetable
    FinancialRatio timetable
    phi (1,1) double {mustBeBetween(phi,0,1)}
    MinInvestment double {mustBeScalarOrEmpty, mustBeBetween(MinInvestment,0,1)}
    MaxInvestment double {mustBeScalarOrEmpty, mustBeBetween(MaxInvestment,0,1)}
    RiskAversion (1,1) double {mustBePositive}
end
arguments (Output)
    X double
end

% --- 0) some introductory variables ---
n = width(Prices); %number of assets
% ---- default bounds and feasibility check ----
if isempty(MinInvestment), MinInvestment = 0; end % no minimum -> long-only
if isempty(MaxInvestment), MaxInvestment = 1; end % no maximum -> at most 100% in one asset
if n*MaxInvestment < 1 || n*MinInvestment > 1
    error('Bounds are incompatible with full investment: n*MaxInvestment must be >= 1 and n*MinInvestment <= 1.')
end

% ---- 1) Risk matrix H (scaled by the risk aversion) ----
rr = tick2ret(Prices);
rr = rr.Variables;
Sigma_rr = cov(rr).*252;
H = 2.*RiskAversion.*Sigma_rr;

% ---- 3) Mean return (used inside the M vector) ----
mu_rr = mean(rr).*252;

% ---- 4) Objective return vector M ----
mu_obj = FinancialRatio.Variables; % extract the variables
mu_obj = mean(mu_obj);

% ---- 5) Standardization and return vector M ----
z_rr  = (mu_rr  - mean(mu_rr)) ./ std(mu_rr);   % standardized mean returns
z_obj = (mu_obj - mean(mu_obj)) ./ std(mu_obj); % standardized financial ratio
M = phi.*z_rr+(1-phi).*z_obj; % convex combination

% ---- 6) Linear constraints ----
% Full investment constraint
Aeq = ones(1,n);
beq = 1;
% Inequality constraints
AA = [];
C1 = [];
% upper bound for each asset
ub = ones(n,1).*MaxInvestment;
% lower bound for each asset
lb = ones(n,1).*MinInvestment;

% ---- 7) Bounds and solver options ----
f  = -M'; % minus sign: we maximize the return (quadprog is a minimizer)
opts_quad = optimoptions('quadprog','Display','none','MaxIterations',1000);

% ---- 8) Optimal portfolio for the given risk aversion ----
[X,~,exitflag] = quadprog(H,f,AA,C1,Aeq,beq,lb,ub,[],opts_quad); % maximize M*x - lambda*x'*Sigma*x
fprintf('=== Optimization: Convex Return Definition (lambda = %g) === \n', RiskAversion);
fprintf('Optimization: exitflag = %d\n', exitflag);
end
