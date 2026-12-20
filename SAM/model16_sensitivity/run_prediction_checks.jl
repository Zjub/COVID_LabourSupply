# Two empirical checks, distinct from numerical verification.
# Optional ARGS: original solver path, existing CSV output directory.
include("run_sensitivity.jl")
using Base.Threads

# Fix the grid before obtaining outcomes. No amplitude from the full fit.
const PRED_COSTS = (0.0, 10.0, 20.0, 30.0)
const PRED_AMPLITUDES = (0.15, 0.30, 0.50, 0.70)
const PRED_FINDING_TARGET = -1.71

function prediction_case(common_pct, amplitude)
    spec = ModelSpec16()
    common_cost = common_pct * spec.wage / 100
    # Generic starting values, not the full-fit estimates.
    seed = [invbounded16(v,b...) for (v,b) in zip(
        (0.05, 1.0, 0.05, 0.01, 0.0, 0.05, amplitude), BOUNDS)]
    f = fit(spec, seed; nz=0.0, common_cost, starts=3)
    @assert f.converged "Prediction-fit optimization did not converge"
    p = f.ev.p
    pre = pre_environment16(p, spec)
    policy = evaluate(f.x, spec; nz=0.0, common_cost, benefit=true)
    scenario(e) = (find=100 * e.pred[(:finding,:main,:interaction)],
                   sep=100 * e.pred[(:separation,:main,:interaction)])
    policy_di = scenario(policy)
    function at(w)
        ev = evaluate(f.x, spec; nz=0.0, common_cost, recipient=w * spec.wage / 100)
        @assert isapprox(sum(abs2, ev.residual[TRAIN]), f.loss; atol=1e-9)
        return (wedge_pct_wage=w, main_find_pp=scenario(ev).find, main_sep_pp=scenario(ev).sep), f.x
    end
    grid = [first(at(w)) for w in -60.0:2.0:60.0]
    alt = threshold(grid, at, :main_find_pp, PRED_FINDING_TARGET)
    if !isnothing(alt)
        @assert abs(alt.main_find_pp-PRED_FINDING_TARGET) < .005
    end
    baseline_di = scenario(f.ev)
    result = (; common_pct, amplitude, loss=f.loss, convergence=f.converged,
        start_loss_spread=f.spread, baseline_find_pp=baseline_di.find, baseline_sep_pp=baseline_di.sep,
        policy_find_pp=policy_di.find, policy_sep_pp=policy_di.sep,
        recipient_wedge_pct=isnothing(alt) ? missing : alt.wedge_pct_wage,
        alternative_find_pp=isnothing(alt) ? missing : alt.main_find_pp,
        alternative_sep_pp=isnothing(alt) ? missing : alt.main_sep_pp)
    paths = NamedTuple[]
    for name in ("policy_on", "work_cost_only")
        name == "work_cost_only" && isnothing(alt) && continue
        rec = name == "work_cost_only" ? alt.wedge_pct_wage * spec.wage / 100 : 0.0
        benefit = name == "policy_on" ? benefit_post16(spec) : benefit_pre16(spec)
        env = Environment16(mu=p.mu_post, kappa=p.kappa, benefits=(benefit,0.0,0.0),
            work_costs=(common_cost+rec,common_cost,common_cost), common_sep_shock=p.common_sep_shock)
        weekly = simulate_path16(pre,env,p.sep,spec)
        append!(paths, [(; common_pct, amplitude, scenario=name,
            # The first post-announcement weekly observation is event day 7.
            event_day=7*(r.week-spec.shock_start+1),
            finding=100*(r.find_AB-r.find_NZ), separation=100*(r.sep_AB-r.sep_NZ))
            for r in eachrow(weekly)])
    end
    return (;result, paths)
end

settings = [(c,a) for c in PRED_COSTS for a in PRED_AMPLITUDES]
runs = Vector{Any}(undef,length(settings))
@threads for i in eachindex(settings)
    runs[i] = prediction_case(settings[i]...)
end
CSV.write(joinpath(OUT, "prediction_checks_cross_outcome.csv"), [r.result for r in runs])
CSV.write(joinpath(OUT, "prediction_checks_model_weeks.csv"), reduce(vcat,[r.paths for r in runs]))
println("Wrote ", length(runs), " held-out settings and their weekly paths.")
