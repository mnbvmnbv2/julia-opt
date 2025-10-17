using Plots
using Random
using Distances
using HiGHS
using JuMP

MAX_SIZE = 100
NUM_POINTS = 25
MIN_DEMAND = 10
MAX_DEMAND = 100
FACILITY_COST = 1500
TRANSPORT_COST = 1
FACILITY_SIZE = 750


function create_2d_map(max_size, num_points, min_demand, max_demand)
    # Generate random points
    points = [rand(1:max_size, 2) for _ in 1:num_points]

    # Calculate Euclidean distances
    distances = [euclidean(points[i], points[j]) for i in 1:num_points, j in 1:num_points]

    # Generate random demands
    demands = rand(min_demand:max_demand, num_points)

    return points, distances, demands
end

points, distances, demands = create_2d_map(MAX_SIZE, NUM_POINTS, MIN_DEMAND, MAX_DEMAND)

num_cities = length(points)

# optimize
m = Model(HiGHS.Optimizer)
# Where to place the facilities
@variable(m, x[1:num_cities], Bin)
# Which cities are served by which facilities
@variable(m, y[1:num_cities, 1:num_cities] >= 0, Int)
# Minimize the number of facilities used and transportation costs
@objective(m, Min, sum(x) * FACILITY_COST + sum(y .* distances) * TRANSPORT_COST)
# Constraints
# fullfill demands
@constraint(m, [j=1:num_cities], sum(y[i, j] for i in 1:num_cities) >= demands[j])
@constraint(m, [i=1:num_cities], sum(y[i, j] for j in 1:num_cities) <= x[i] * FACILITY_SIZE)
# solve
optimize!(m)

# print results
println("Objective value: ", objective_value(m))
println("Facilities used: ", sum(value.(x)))
# Print all cities served by each facility
for i in 1:num_cities
    if value(x[i]) > 0
        println("Facility $i serves cities: ", [j for j in 1:num_cities if value(y[i, j]) > 0])
    end
end

function plot_solution()
    # plot
    # Every ficility is a green point, all else are blue
    scatter([points[i][1] for i in 1:num_cities if value(x[i]) > 0], [points[i][2] for i in 1:num_cities if value(x[i]) > 0], color=:green, label="Facilities")
    scatter!([points[i][1] for i in 1:num_cities if value(x[i]) == 0], [points[i][2] for i in 1:num_cities if value(x[i]) == 0], color=:blue, label="Cities")

    # Add lines between facilities and cities served by them, don't add to legend
    for i in 1:num_cities
        if value(x[i]) > 0
            for j in 1:num_cities
                if value(y[i, j]) > 0
                    plot!([points[i][1], points[j][1]], [points[i][2], points[j][2]], color=:green, label="")
                end
            end
        end
    end

    # Add demands to cities
    for i in 1:num_cities
        annotate!(points[i][1], points[i][2], text("Demand: $(demands[i])", :left, 7))
    end

    # Display plot
    display(plot!())
end

plot_solution()