function [X] = PortfolioMarkowitz(Prices,MinInvestment,MaxInvestment,ReturnLevel)
% "PortfolioMarkowitz" computes a long-only mean-variance (Markowitz)
% efficient frontier, in which the expected-return vector is the sample
% mean of the Prices returns:
%
%     M = mean(return(Prices))
%
% Risk is the portfolio variance x'*Sigma*x, with Sigma the sample
% covariance of Prices returns. For P = 10 target values of M*x, equally
% spaced between the minimum-variance portfolio and the maximum-M
% portfolio, it solves
%
%     min x'*Sigma*x   s.t.  M*x = target,  sum(x) = 1,
%                            MinInvestment <= x_i <= MaxInvestment.
%
% INPUTS:
% > Prices = T-by-n timetable of periodic asset prices. Used for both the
%       mean return and the covariance matrix.
% > MinInvestment = minimum investment in each asset [can be empty,
%       default 0].
% > MaxInvestment = maximum investment in each asset [can be empty,
%       default 1].
% > ReturnLevel = required return level, integer from 1 (minimum variance)
%       to 10 (maximum return).
%
% OUTPUT:
% > X = n-by-1 vector of portfolio weights: the point ReturnLevel of the
%       10-point efficient frontier.
%
% Some used functions comes from MATLAB® "Optimization Toolbox" and
% "Financial Toolbox"

arguments (Input)
    Prices timetable
    MinInvestment double {mustBeScalarOrEmpty, mustBeBetween(MinInvestment,0,1)}
    MaxInvestment double {mustBeScalarOrEmpty, mustBeBetween(MaxInvestment,0,1)}
    ReturnLevel (1,1) {mustBeInteger, mustBeBetween(ReturnLevel,1,10)}
end

arguments (Output)
    X double
end

% --- 0) some introductory variables ---
n = width(Prices); % number of assets
P = 10; % number of frontier points

% ---- default bounds and feasibility check ----
if isempty(MinInvestment), MinInvestment = 0; end % no minimum -> long-only
if isempty(MaxInvestment), MaxInvestment = 1; end % no maximum -> at most 100% in one asset
if n*MaxInvestment < 1 || n*MinInvestment > 1
    error('Bounds are incompatible with full investment: n*MaxInvestment must be >= 1 and n*MinInvestment <= 1.')
end

% ---- 1) Risk matrix H  ----
rr = tick2ret(Prices);
rr = rr.Variables;
Sigma_rr = cov(rr);
H = 2.*Sigma_rr;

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
f  = zeros(n,1);
opts_quad = optimoptions('quadprog','Display','none','MaxIterations',1000);
opts_lin = optimoptions('linprog','Display','none');

% ---- 5) Feasible return range (min-risk point and max return) ----
x_sol = quadprog(H,f,AA,C1,Aeq,beq,lb,ub,[],opts_quad); %solving for the minimum variance portfolio
pi_min_feasible = M*x_sol; % return of min-risk portfolio
[~,ret_max] = linprog(-M,AA,C1,Aeq,beq,lb,ub,opts_lin); % maximize M*x (it's negative since linprog is a minimizer)
pi_max_feasible = -ret_max;
pi_vec_M = linspace(pi_min_feasible,pi_max_feasible,P); % creating the array of returns

% ---- 6)  Frontier for each level of risk return ----
X = NaN(n,P); %pre-allocation
Aeq_frontier = [Aeq; M]; % full investment and target return
for j = 1:P
    beq_frontier = [beq; pi_vec_M(j)]; % for each level of return (and full investment)...
    [X(:,j),fval,exitflag(j)] = quadprog(H,f,AA,C1,Aeq_frontier,beq_frontier,lb,ub,[],opts_quad); %...minimize the variance
end
X = X(:,ReturnLevel);

fprintf('=== Optimization: Markowitz === \n');
fprintf('Optimization: %d/%d solutions\n', sum(exitflag==1), P);


end
