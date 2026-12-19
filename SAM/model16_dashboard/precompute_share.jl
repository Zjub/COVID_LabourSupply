# Export only aggregate Model 16 predictions; no microdata, fitting, or network.
include("solve_live.jl")
profiles = CSV.read(joinpath(@__DIR__, "..", "model16_sensitivity", "results",
    "common_cost_profiles.csv"), DataFrame)
grid = filter(r -> r.wedge_pct_wage in -60:5:60, profiles)
@assert nrow(grid) == 700
rows = NamedTuple[]
for r in eachrow(grid), supplement in (0,14,28)
    is_nz = r.mode == "NZ"
    common, wedge = r.common_pct_wage, r.wedge_pct_wage
    amp = r.sep_amplitude < .2 ? "lower" : "reference"
    v = live_scenario(common, is_nz ? 0 : wedge, is_nz ? wedge : 0,
                      supplement, amp, common, false; calibrated=r)
    for (actual, expected) in zip(v[[7,14,21,28]],
        (r.main_find_pp,r.main_sep_pp,r.placebo_find_pp,r.placebo_sep_pp))
        @assert isapprox(actual, expected; atol=1e-6) (amp,common,r.mode,wedge,actual,expected)
    end
    @assert supplement != 0 || (v[5] == 0 && v[12] == 0)
    push!(rows,(; amplitude=amp, common=Int(common), mode=r.mode, wedge=Int(wedge),
        supplement, finding_work=v[4], finding_supplement=v[5], finding_other=v[1],
        finding_total=v[6], separation_work=v[11], separation_supplement=v[12],
        separation_other=v[8], separation_total=v[13]))
end
CSV.write(joinpath(@__DIR__, "share_contributions.csv"), rows)
println("Verified ", length(rows), " scenarios against saved Supplement-off recipient and placebo DiDs.")
