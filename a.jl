using Plots
using Random
using HiGHS
using JuMP

NUM_ITEMS = 100
NUM_PRIORITIES = 5
NUM_PEOPLE = 25

print([[j for j in 1:NUM_PRIORITIES] for i in 1:NUM_ITEMS])


# optimize
m = Model(HiGHS.Optimizer)
# Which cities are served by which facilities
@variable(m, y[1:num_cities, 1:num_cities] >= 0, Int)
# Minimize the number of facilities used and transportation costs
@objective(m, Min, sum(x) * FACILITY_COST + sum(y .* distances) * TRANSPORT_COST)
# Constraints
# fullfill demands
@constraint(m, [j = 1:num_cities], sum(y[i, j] for i in 1:num_cities) >= demands[j])
@constraint(m, [i = 1:num_cities], sum(y[i, j] for j in 1:num_cities) <= x[i] * FACILITY_SIZE)
# solve
optimize!(m)

# print results
# println("Objective value: ", objective_value(m))
# println("Facilities used: ", sum(value.(x)))
# Print all items
# for i in 1:NUM_ITEMS
#     println("Item $i has priority: ", [j for j in 1:NUM_PRIORITIES if value(y[i, j]) > 0])
# end
