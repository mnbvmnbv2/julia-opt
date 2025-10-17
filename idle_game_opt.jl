# using Plots
using Random
# using HiGHS
using JuMP
using EAGO 
# using SCIP
# using Juniper
# using Alpine
# using Ipopt

COST_INCREASE = [1.07,1.15,1.25] # Multiplier
INCOMES = [3, 5, 8]
NUM_INCOMES = length(INCOMES)
COSTS = [1, 2, 3]
COST_INCREASE_STEP = [0.1, 0.2, 0.3]
BUDGET = 200

m = Model(EAGO.Optimizer)

@variable(m, 0 <= x[1:NUM_INCOMES] <= BUDGET, Int)

@objective(m, Max, sum(x[i] * INCOMES[i] for i in 1:NUM_INCOMES))

@constraint(m, budget_constraint, sum(x[i] * (COSTS[i] + ((x[i] - 1)/2) * COST_INCREASE_STEP[i]) for i in 1:NUM_INCOMES) <= BUDGET)

optimize!(m)

# print results
# println("Objective value: ", objective_value(m))
# for i in 1:NUM_INCOMES
#     if value(x[i]) > 0
#         println("Buy ", value(x[i]), " of income-stream ", i)
#         println("Cost ", value(x[i]) * (COSTS[i] + ((value(x[i]) - 1)/2) * COST_INCREASE_STEP[i]))
#         println("Income ", value(x[i]) * INCOMES[i])
#     end
# end
