# Run with Julia. Optional arguments are the path to Model 16 and output directory.
using LinearAlgebra

const MODEL = length(ARGS) >= 1 ? abspath(ARGS[1]) : joinpath(
    raw"C:\Users\OEM\Documents\GitHub\TVHENZ\e61 Projects\COVID Aust NZ\SAM",
    "16_three_agent_toy_model.jl")
include(MODEL)
const OUT = length(ARGS) >= 2 ? abspath(ARGS[2]) : joinpath(@__DIR__, "results")
mkpath(OUT)
const TARGETS = regression_targets16()
const KEYS = [(r.outcome,r.panel,r.term) for r in eachrow(TARGETS)]
# Withhold both recipient DiDs. All pre-period coefficients and the repeated
# NZ post changes and non-recipient DiDs remain in the objective.
const TRAIN = [!(k[2] == :main && k[3] == :interaction) for k in KEYS]
const BASE_VALUES = [0.05413, 1.0, 0.05022, 0.006665, 0.0, 0.04796, 0.379135]
const BOUNDS = [(0.005,0.5),(0.005,200.0),(0.005,0.5),(0.0,0.15),
                (-0.15,0.15),(0.001,0.12),(0.0,0.8)]
const BASE_X = [invbounded16(v,b...) for (v,b) in zip(BASE_VALUES, BOUNDS)]

function evaluate(x, spec; nz=nothing, recipient=0.0, benefit=false, common_cost=0.0)
    p = decode_params16(x, spec)
    nz_cost = isnothing(nz) ? p.nz_work_cost_diff : nz
    env = Environment16(mu=p.mu_post, kappa=p.kappa,
        benefits=(benefit ? benefit_post16(spec) : benefit_pre16(spec),0.0,0.0),
        work_costs=(common_cost+recipient,common_cost,common_cost+nz_cost),
        common_sep_shock=p.common_sep_shock)
    pre_env = pre_environment16(p,spec)
    pre = stationary_outcome16(pre_env,p.sep,spec)
    post = shock_means16(simulate_path16(pre_env,env,p.sep,spec))
    pred = predict_regressions16(pre,post,TARGETS)
    residual = ([pred[k] for k in KEYS] .- TARGETS.estimate) ./ TARGETS.se
    return (; p,pre,post,pred,residual)
end

function fit(spec, seed; free=[1,3,4,6], mask=TRAIN, starts=1, kwargs...)
    assemble(y) = (x=copy(seed); x[free]=y; x)
    function loss(y)
        r = evaluate(assemble(y),spec;kwargs...).residual
        return sum(abs2,r[mask])
    end
    guesses = [seed[free] .+ (j-1)*0.22 .* cos.(eachindex(free)) for j in 1:starts]
    opts = [optimize(loss,y,NelderMead(),Optim.Options(iterations=1500,
            f_tol=1e-12, x_tol=1e-8)) for y in guesses]
    best = opts[argmin(Optim.minimum.(opts))]
    x = assemble(Optim.minimizer(best))
    return (; x, loss=Optim.minimum(best), converged=Optim.converged(best),
        spread=maximum(Optim.minimum.(opts))-Optim.minimum(best),
        ev=evaluate(x,spec;kwargs...))
end

function row(out, spec, nz, recipient, wedge, variant, mode)
    r=out.ev; p=r.p
    did(o,panel) = 100*r.pred[(o,panel,:interaction)]
    return (variant=variant, mode=mode, wedge_pct_wage=wedge,
        nz_pct_wage=100*nz/spec.wage, recipient_pct_wage=100*recipient/spec.wage,
        training_loss=out.loss, converged=out.converged, start_loss_spread=out.spread,
        mu_pre=p.mu_pre, mu_post=p.mu_post, common_sep=p.common_sep_shock,
        sep_base=p.sep.base, sep_amplitude=p.sep.amp,
        near_fit_bound=any(min(v-lo,hi-v)<1e-5*(hi-lo)
                           for (v,(lo,hi)) in zip((p.mu_pre,p.mu_post,p.common_sep_shock,p.sep.base),BOUNDS[[1,3,4,6]])),
        main_find_pp=did(:finding,:main), main_sep_pp=did(:separation,:main),
        placebo_find_pp=did(:finding,:placebo), placebo_sep_pp=did(:separation,:placebo),
        pre_rec_find_pct=100*r.pre.finding[1], pre_rec_sep_pct=100*r.pre.separation[1],
        pre_nonrec_find_pct=100*r.pre.finding[2], pre_nonrec_sep_pct=100*r.pre.separation[2],
        pre_nz_find_pct=100*r.pre.finding[3], pre_nz_sep_pct=100*r.pre.separation[3],
        post_rec_find_pct=100*r.post.finding[1], post_rec_sep_pct=100*r.post.separation[1],
        post_nonrec_find_pct=100*r.post.finding[2], post_nonrec_sep_pct=100*r.post.separation[2],
        post_nz_find_pct=100*r.post.finding[3], post_nz_sep_pct=100*r.post.separation[3])
end

function make_profile(spec, amplitude, variant, mode)
    seed=copy(BASE_X)
    seed[7]=invbounded16(amplitude,BOUNDS[7]...)
    # Recipient work costs affect only the two held-out moments, so the
    # same fitted nuisance parameters apply at every recipient grid point.
    recipient_fit = mode == "recipient" ? fit(spec,seed;nz=0.0,starts=3) : nothing
    cache = Dict{Float64,Any}()
    function at(wedge, start=seed; starts=1)
        haskey(cache,wedge) && return cache[wedge]
        nz = mode == "NZ" ? wedge*spec.wage/100 : 0.0
        rec = mode == "recipient" ? wedge*spec.wage/100 : 0.0
        if isnothing(recipient_fit)
            nearest = isempty(cache) ? start : cache[argmin(k->abs(k-wedge),collect(keys(cache)))][2]
            f = fit(spec,nearest; nz=nz,starts=starts)
        else
            f = merge(recipient_fit,(ev=evaluate(recipient_fit.x,spec;nz=0.0,recipient=rec),))
            @assert abs(sum(abs2,f.ev.residual[TRAIN])-f.loss)<1e-9
        end
        cache[wedge]=(row(f,spec,nz,rec,wedge,variant,mode),f.x)
        return cache[wedge]
    end
    out = NamedTuple[]
    for direction in (1,-1)
        x=seed
        for step in (direction==1 ? (0:2:60) : (2:2:60))
            r,x=at(direction*step,x;starts=step in (0,24,44,60) ? 3 : 1)
            push!(out,r)
        end
    end
    return sort(out;by=r->r.wedge_pct_wage),at
end

function threshold(profile,at,field,target)
    hits=NamedTuple[]
    # Scan the entire grid, including both signs and any nonmonotonic regions.
    for (a,b) in zip(profile[1:end-1],profile[2:end])
        lo,hi=a.wedge_pct_wage,b.wedge_pct_wage
        val(r)=getproperty(r,field)-target
        if val(a)==0
            push!(hits,a)
        elseif val(b)==0
            push!(hits,b)
        elseif signbit(val(a)) != signbit(val(b))
            for _ in 1:11
                mid=(lo+hi)/2
                r,_=at(mid)
                if signbit(val(r))==signbit(val(a))
                    lo=mid
                else
                    hi=mid
                end
            end
            r,_=at((lo+hi)/2)
            abs(val(r)) < 0.005 && push!(hits,r)
        end
    end
    return isempty(hits) ? nothing : hits[argmin(abs(r.wedge_pct_wage) for r in hits)]
end

function run()
    s=ModelSpec16()
    checks=NamedTuple[]
    full=fit(s,BASE_X;free=[1,3,4,5,6,7],mask=trues(length(KEYS)),benefit=true,starts=3)
    restricted=fit(s,BASE_X;free=[1,3,4,6,7],mask=trues(length(KEYS)),nz=0.0,benefit=true,starts=3)
    for (name,f,nz) in [("free_wedge",full,nothing),("zero_wedge",restricted,0.0)]
        p=f.ev.p; pre=pre_environment16(p,s)
        steady=stationary_outcome16(pre,p.sep,s)
        no_shock=shock_means16(simulate_path16(pre,pre,p.sep,s))
        error=maximum(abs, [steady.finding...;steady.separation...] -
            [no_shock.finding...;no_shock.separation...])
        @assert error < 1e-9
        @assert abs(f.loss - (isnothing(nz) ? 1.155596 : 1.280573)) < 5e-5
        h=1e-4
        bump(i)=[j==i ? h : 0.0 for j in eachindex(f.x)]
        J=hcat([(evaluate(f.x+bump(i),s;nz=nz,benefit=true).residual -
                 evaluate(f.x-bump(i),s;nz=nz,benefit=true).residual)/(2h) for i in 1:7]...)
        cols=isnothing(nz) ? [1,3,4,5,6,7] : [1,3,4,6,7]
        sv=svdvals(J[:,cols])
        @assert minimum(sv)>1e-6
        !isnothing(nz) || @assert minimum(svdvals(J))<1e-6
        @assert maximum(abs(f.ev.pred[(o,:main,:post)]-f.ev.pred[(o,:placebo,:post)])
                        for o in (:finding,:separation))<1e-12
        push!(checks,(fit=name,loss=f.loss,converged=f.converged,start_loss_spread=f.spread,
            no_shock_max_abs_error=error, free_directions=length(cols),
            rank_before_scale_fix=sum(svdvals(J).>1e-6),
            smallest_normalized_singular_value=minimum(sv), condition_number=maximum(sv)/minimum(sv)))
        for (i,k) in enumerate(KEYS)
            push!(fit_rows,(fit=name,outcome=k[1],panel=k[2],term=k[3],data=TARGETS.estimate[i],
                se=TARGETS.se[i],model=f.ev.pred[k]))
        end
    end
    CSV.write(joinpath(OUT,"verification.csv"),checks)
    CSV.write(joinpath(OUT,"full_fit_moments.csv"),fit_rows)

    variants=[("reference",s,restricted.ev.p.sep.amp),
              ("sep_amp_low",s,0.15),("sep_amp_high",s,0.70),
              ("sep_dispersion_low",ModelSpec16(separation_dispersion=0.03),restricted.ev.p.sep.amp),
              ("sep_dispersion_high",ModelSpec16(separation_dispersion=0.06),restricted.ev.p.sep.amp),
              ("search_only",ModelSpec16(channel=:search_only),restricted.ev.p.sep.amp),
              ("short_episode",ModelSpec16(shock_end=29),restricted.ev.p.sep.amp)]
    profiles=NamedTuple[]; results=NamedTuple[]
    for (name,spec,amp) in variants, mode in ("NZ","recipient")
        prof,at=make_profile(spec,amp,name,mode)
        append!(profiles,prof)
        for (label,field,target) in [("job_finding",:main_find_pp,-1.71),
             ("separation",:main_sep_pp,3.72),("separation_JK",:main_sep_pp,2.60)]
            hit=threshold(prof,at,field,target)
            push!(results, summary_row(name,mode,label,hit,prof,field,target))
        end
        for (label,sep_target,sep_se) in [("joint",3.72,1.40),("joint_JK",2.60,1.00)]
            distance(r)=hypot((r.main_find_pp+1.71)/0.82,(r.main_sep_pp-sep_target)/sep_se)
            nearest=prof[argmin(distance.(prof))]
            # Refine the nearest grid point at increments of 0.25% of wages.
            refined=[first(at(w)) for w in clamp.(nearest.wedge_pct_wage .+ (-2:0.25:2),-60,60)]
            nearest=refined[argmin(distance.(refined))]
            push!(results,summary_row(name,mode,label,nearest,prof,:main_sep_pp,sep_target;
                                      joint_distance=distance(nearest)))
        end
        println("Finished ",name," / ",mode)
        CSV.write(joinpath(OUT,"profiles.csv"),profiles)
        CSV.write(joinpath(OUT,"tipping_points.csv"),results)
    end
    @assert all(r->all(isfinite,(r.main_find_pp,r.main_sep_pp,r.training_loss)),profiles)
    CSV.write(joinpath(OUT,"profiles.csv"),profiles)
    CSV.write(joinpath(OUT,"tipping_points.csv"),results)
end

function summary_row(name,mode,label,hit,prof,field,target;joint_distance=missing)
    fields=isempty(prof) ? () : keys(first(prof))
    fallback=NamedTuple{fields}(ntuple(_->missing,length(fields)))
    values=isnothing(hit) ? fallback : hit
    return merge(values,(variant=name,mode=mode,target=label,
        result=isnothing(hit) ? "no crossing on grid" : ismissing(joint_distance) ? "crossing" : "closest joint point",
        target_pp=target, joint_scaled_distance=joint_distance,
        within_original_wedge_bound=isnothing(hit) ? missing : abs(hit.wedge_pct_wage)<=100*0.15/0.55,
        grid_min_pp=minimum(getproperty(r,field) for r in prof),
        grid_max_pp=maximum(getproperty(r,field) for r in prof)))
end

const fit_rows=NamedTuple[]
if abspath(PROGRAM_FILE)==@__FILE__
    run()
end
