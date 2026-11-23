function [PF] = Backtesting(C, OptimalWeights, ReturnsHoldingWindow)
% "Backtesting" is a function to compute the value of a portfolio over
% time.
%   INPUT
%   C = initial investment of a capital C
%   OptimalWeights = is a matrix TxN of optimal weights for each level  
% We suppose an initial investment of a capital C. The investment is
% split into the optimal 


arguments (Input)
    C (1,1) double
    OptimalWeights double
    ReturnsHoldingWindow timetable
end

arguments (Output)
    PF
end




end