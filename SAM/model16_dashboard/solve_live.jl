# Use the original Model 16 and the manuscript's sensitivity-fit objective.
include(joinpath(@__DIR__, "..", "model16_sensitivity", "run_sensitivity.jl"))

const ANCHORS = CSV.read(joinpath(@__DIR__, "..", "model16_sensitivity", "results",
    "common_cost_baseline.csv"), DataFrame)
const DEFAULT_SPEC = ModelSpec16()

function live_scenario(common, recipient, nz, supplement, amplitude, anchor, refit;
                       calibrated=nothing)
    spec = DEFAULT_SPEC
    amp = amplitude == "reference" ? 0.379135 : 0.15
    base = isnothing(calibrated) ? only(eachrow(ANCHORS[(ANCHORS.common_pct_wage .== anchor) .&
        isapprox.(ANCHORS.sep_amplitude, amp; atol=1e-10), :])) : calibrated
    seed = [invbounded16(v, b...) for (v,b) in zip(
        (base.mu_pre, 1.0, base.mu_post, base.common_sep, 0.0, base.sep_base, amp), BOUNDS)]
    wages(x) = Float64(x) * spec.wage / 100
    common_cost = wages(common)
    rec_cost, nz_cost = wages(recipient), wages(nz)
    f = refit ? fit(spec, seed; starts=3, common_cost, recipient=rec_cost, nz=nz_cost) : nothing
    x = refit ? f.x : seed
    p = decode_params16(x, spec)
    pre_env = pre_environment16(p, spec)
    pre = stationary_outcome16(pre_env, p.sep, spec)
    function scenario(c, r, n, b)
        env = Environment16(mu=p.mu_post, kappa=p.kappa,
            benefits=(benefit_pre16(spec) + b, 0.0, 0.0),
            work_costs=(c+r, c, c+n), common_sep_shock=p.common_sep_shock)
        post = shock_means16(simulate_path16(pre_env, env, p.sep, spec))
        return predict_regressions16(pre, post, TARGETS)
    end
    no_shock = predict_regressions16(pre,
        shock_means16(simulate_path16(pre_env, pre_env, p.sep, spec)), TARGETS)
    background = scenario(0.0,0.0,0.0,0.0)
    common_only = scenario(common_cost,0.0,0.0,0.0)
    work_on = scenario(common_cost,rec_cost,nz_cost,0.0)
    all_on = scenario(common_cost,rec_cost,nz_cost,wages(supplement))
    residual = ([work_on[k] for k in KEYS] .- TARGETS.estimate) ./ TARGETS.se
    loss = sum(abs2,residual[TRAIN])
    refit && @assert isapprox(loss, f.loss; atol=1e-9)
    near = any(min(v-lo,hi-v)<1e-5*(hi-lo)
        for (v,(lo,hi)) in zip((p.mu_pre,p.mu_post,p.common_sep_shock,p.sep.base),BOUNDS[[1,3,4,6]]))
    values = Float64[]
    for panel in (:main, :placebo), o in (:finding,:separation)
        k = (o,panel,:interaction)
        a,b,c,d,e = (100*s[k] for s in (no_shock, background, common_only, work_on, all_on))
        @assert abs(a) < 1e-9
        @assert isapprox((b-a)+(c-b)+(d-c)+(e-d), e-a; atol=1e-9)
        append!(values,(b-a,c-b,d-c,d-b,e-d,e-a,d-a))
    end
    return (values...,loss,near,p.mu_pre,p.mu_post,p.common_sep_shock,p.sep.base,
        refit ? f.converged : base.converged, refit ? f.spread : base.start_loss_spread)
end

if abspath(PROGRAM_FILE) == @__FILE__
    # Warm up the documented default before accepting requests.
    live_scenario(20.0,0.0,0.0,28.0,"reference",20.0,false)
    println("MODEL16_READY")
    flush(stdout)
    for line in eachline(stdin)
        try
            fields = split(line,'\t')
            length(fields) == 7 || error("Expected seven inputs")
            c,r,n,b = parse.(Float64,fields[1:4])
            values = live_scenario(c,r,n,b,fields[5],parse(Float64,fields[6]),fields[7]=="refit")
            println("MODEL16_OK\t",join(values,'\t'))
        catch err
            showerror(stderr,err,catch_backtrace())
            println(stderr)
            println("MODEL16_ERROR")
        end
        flush(stdout)
    end
end
