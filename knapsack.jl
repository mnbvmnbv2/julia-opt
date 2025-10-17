using JuMP, Ipopt
using Plots
import HiGHS

function solve_knapsack(profit::Vector, weight::Vector, num_items::Vector, capacity)
    n = size(profit)[1]
    model = Model(HiGHS.Optimizer)
    @variable(model, 0 <= x[1:n], Int)
    @constraint(model, sum(weight[i] * x[i] for i in 1:n) <= capacity)
    @constraint(model, sum(x[i] for i in 1:n) <= sum(num_items[i] for i in 1:n))
    @objective(model, Max, sum(profit[i] * x[i] for i in 1:n))
    optimize!(model)
    return value.(x)
    end

n = 1000000

p, w, nu = rand((10:15),n), rand((7:18),n), rand((1:10),n)
# sum of weights
c = sum(w[i] for i in 1:n) * rand((0.5:0.9),1)[1]

# print("Profit: ", p, ", type of p: ", typeof(p), "\n")
# print("Weight: ", w, ", type of w: ", typeof(w), "\n")
# print("Number of items: ", nu, ", type of nu: ", typeof(nu), "\n")
# print("Capacity: ", c, ", type of c: ", typeof(c), "\n")

sol = solve_knapsack(p, w, nu, c);

# println(sol)

# plot the solution and constraints 
# get x y z from the solution
# x, y, z = [sol[1]], [sol[2]], [sol[3]]
# scatter3d(x, y, z, title="3D Scatter Plot", xlabel="X", ylabel="Y", zlabel="Z")

# plot the restrictions
# x = -5:0.5:5
# y = -5:0.5:5
# f(x, y) = sin(sqrt(x^2 + y^2))

# surface(x, y, f, title="3D Surface Plot", xlabel="X", ylabel="Y", zlabel="Z")