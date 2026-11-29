function [X] = PortfolioConvexReturnCombination2(Prices,FinancialRatio,phi,MinInvestment,RiskAversion)
% PortfolioConvexReturnCombination is a function that computes a long-only
% Markowitz portfolio with a fixed risk-aversion coefficient, in which the
% expected-return vector is a convex combination of two return definitions:
%
%     M = phi * mean(return(Prices)) + (1 - phi) * mean(FinancialRatio)
%
%    risk is the portfolio variance x'*Sigma*x, with Sigma the sample
%   covariance of Prices returns.
%
% It solves
%     max M*x - lambda * x'*Sigma*x   s.t.  0.99 <= sum(x) <= 1,
%                                           min_inv <= x_i <= 1.
% which, since quadprog is a minimizer, is written as
%     min 0.5*x'*(2*lambda*Sigma)*x - M*x

% INPUTS:
% > Prices = T-by-n timetable of periodic asset prices.
%       Used for both the first return definition (sample mean) and the
%       covariance matrix.
% > FinancialRatio = T-by-n timetable with the second return definition for the
%       same n assets, same column order. Its sample mean is used.
%       Must be in the same units as the returns in timetable1 (e.g.
%       expected return per period);
% > phi = is the coefficient of the convex combination between value
%       and momentum;
% > MinInvestment = it is the minimum investment in each asset;
% > RiskAversion = it is the risk-aversion coefficient lambda
%       (higher lambda -> less risky portfolio);
%
% OUTPUTS:
% > X = n-by-1 vector of optimal portfolio weights;
%
% *See the paper "Mixing Momentum and Value Strategies in Portfolio
% Optimization" De Angelis Scorsone F.
arguments (Input)
    Prices timetable
    FinancialRatio timetable
    phi (1,1) double {mustBeBetween(phi,0,1)}
    MinInvestment (1,1) double {mustBeBetween(MinInvestment,0,1)}
    RiskAversion (1,1) double {mustBePositive}
end
arguments (Output)
    X double
end
% --- 0) some introductory variables ---
n = width(Prices); %number of assets
% ---- 1) Risk matrix H (scaled by the risk aversion) ----
rr = tick2ret(Prices);
rr = rr.Variables;
Sigma_rr = cov(rr);
H = 2.*RiskAversion.*Sigma_rr;
% ---- 3) Mean return (used inside the M vector) ----
mu_rr = mean(rr);
% ---- 4) Objective return vector M ----
mu_obj = FinancialRatio.Variables; % extract the variables
mu_obj = mean(mu_obj);
% ---- 5) Objective return vector M ----
M = phi.*mu_rr+(1-phi).*mu_obj;
% ---- 6) Linear constraints ----
if MinInvestment == 0
    % we are not considering minimum investment in each industry but only an aggregate constraint
    AA = [ones(1,n); -ones(1,n)];     % sum(x)<=1 and sum(x)>=0.99
    C1 = [1;         -0.99];
    lb = zeros(n,1);
else
    AA = [ones(1,n); -ones(1,n)];   % sum(x)<=1 and sum(x)>=0.99 and each (x) >= Threshold
    C1 = [1;         -0.99];
    lb = ones(n,1).*MinInvestment; % it implies a minimum investment in each stock/elements of "min_inv" percentage
end
% ---- 7) Bounds and solver options ----
f  = -M'; % minus sign: we maximize the return (quadprog is a minimizer)
ub = ones(n,1);
opts_quad = optimoptions('quadprog','Display','none','MaxIterations',1000);
% ---- 8) Optimal portfolio for the given risk aversion ----
[X,~,exitflag] = quadprog(H,f,AA,C1,[],[],lb,ub,[],opts_quad); % maximize M*x - lambda*x'*Sigma*x
fprintf('=== Optimization: Convex Return Definition (lambda = %g) === \n', RiskAversion);
fprintf('Optimization: exitflag = %d\n', exitflag);
end
