function [X] = PortfolioMarkowitz2(Prices,MinInvestment,MaxInvestment, RiskAversion)
% PortfolioMarkowitz2 is a function that computes a long-only
% Markowitz portfolio with a fixed risk-aversion coefficient, in which the
% expected-return vector is the sample mean of the Prices returns:
%
%     M = mean(return(Prices))
%
%    risk is the portfolio variance x'*Sigma*x, with Sigma the sample
%   covariance of Prices returns.
%
% It solves
%     max M*x - lambda * x'*Sigma*x   s.t.  sum(x) = 1,
%                                           MinInvestment <= x_i <= MaxInvestment.
% which, since quadprog is a minimizer, is written as
%     min 0.5*x'*(2*lambda*Sigma)*x - M*x
%
% INPUTS:
% > Prices = T-by-n timetable of periodic asset prices.
%       Used for both the mean return and the covariance matrix.
% > MinInvestment = it is the minimum investment in each asset [can be empty, default 0];
% > MaxInvestment = it is the maximum investment in each asset [can be empty, default 1];
% > RiskAversion = it is the risk-aversion coefficient lambda
%       (higher lambda -> less risky portfolio);
%
% OUTPUTS:
% > X = n-by-1 vector of optimal portfolio weights;
%
% Some used functions comes from "MATLAB® Optimization Toolbox"

arguments (Input)
    Prices timetable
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
Sigma_rr = cov(rr);
H = 2.*RiskAversion.*Sigma_rr;

% ---- 2) Objective return vector M (mean of the returns) ----
M = mean(rr);

% ---- 3) Linear constraints ----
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

% ---- 4) Bounds and solver options ----
f  = -M'; % minus sign: we maximize the return (quadprog is a minimizer)
opts_quad = optimoptions('quadprog','Display','none','MaxIterations',1000);

% ---- 5) Optimal portfolio for the given risk aversion ----
[X,~,exitflag] = quadprog(H,f,AA,C1,Aeq,beq,lb,ub,[],opts_quad); % maximize M*x - lambda*x'*Sigma*x

fprintf('=== Optimization: Markowitz (lambda = %g) === \n', RiskAversion);
fprintf('Optimization: exitflag = %d\n', exitflag);

end
