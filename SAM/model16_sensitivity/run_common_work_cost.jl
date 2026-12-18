# Read-only use of the original Model 16 solver. All costs are shares of wages.
include("run_sensitivity.jl")
using Base.Threads

function common_profile(common_pct, amplitude)
    s=ModelSpec16()
    seed=copy(BASE_X)
    seed[7]=invbounded16(amplitude,BOUNDS[7]...)
    common_cost=common_pct*s.wage/100
    baseline=fit(s,seed;nz=0.0,common_cost,starts=3)
    all_rows=NamedTuple[]
    summaries=NamedTuple[]
    for mode in ("NZ","recipient")
        cache=Dict{Float64,Any}()
        function at(w)
            get!(cache,Float64(w)) do
                nz=mode=="NZ" ? w*s.wage/100 : 0.0
                rec=mode=="recipient" ? w*s.wage/100 : 0.0
                f=if iszero(w)
                    baseline
                elseif mode=="recipient"
                    ev=evaluate(baseline.x,s;nz=0.0,recipient=rec,common_cost)
                    @assert abs(sum(abs2,ev.residual[TRAIN])-baseline.loss)<1e-9
                    merge(baseline,(ev=ev,))
                else
                    start=isempty(cache) ? baseline.x :
                        cache[argmin(k->abs(k-w),collect(keys(cache)))][2]
                    fit(s,start;nz,common_cost)
                end
                result=row(f,s,nz,rec,w,"common_cost",mode)
                return merge(result,(common_pct_wage=common_pct,)),f.x
            end
        end
        at(0.0)
        for step in 5:5:60, direction in (-1,1)
            at(Float64(step*direction))
        end
        grid=sort([r for (r,_) in values(cache)];by=r->r.wedge_pct_wage)
        for (label,field,target) in [("job_finding",:main_find_pp,-1.71),
                                    ("separation",:main_sep_pp,3.72),
                                    ("separation_JK",:main_sep_pp,2.60)]
            hit=threshold(grid,at,field,target)
            push!(summaries,merge(summary_row("common_cost",mode,label,hit,grid,field,target),
                (common_pct_wage=common_pct, separation_amplitude=amplitude)))
        end
        for (label,sep_target,sep_se) in [("joint",3.72,1.40),("joint_JK",2.60,1.00)]
            distance(r)=hypot((r.main_find_pp+1.71)/0.82,(r.main_sep_pp-sep_target)/sep_se)
            best=grid[argmin(distance.(grid))]
            refined=[first(at(w)) for w in clamp.(best.wedge_pct_wage .+ (-5:0.5:5),-60,60)]
            best=refined[argmin(distance.(refined))]
            push!(summaries,merge(summary_row("common_cost",mode,label,best,grid,
                :main_sep_pp,sep_target;joint_distance=distance(best)),
                (common_pct_wage=common_pct,separation_amplitude=amplitude)))
        end
        append!(all_rows,[r for (r,_) in values(cache)])
    end
    # Repeat the policy-equivalence check for each common work cost.
    increment=benefit_post16(s)-benefit_pre16(s)
    on=evaluate(baseline.x,s;nz=0.0,common_cost,benefit=true)
    substitute=evaluate(baseline.x,s;nz=0.0,common_cost,recipient=increment)
    equivalence_error=maximum(abs, on.residual-substitute.residual)
    @assert equivalence_error < 1e-9
    base_row=merge(row(baseline,s,0.0,0.0,0.0,"common_cost","zero differential"),
        (common_pct_wage=common_pct,equivalence_error=equivalence_error,
         policy_find_pp=100*(on.post.finding[1]-baseline.ev.post.finding[1]),
         policy_sep_pp=100*(on.post.separation[1]-baseline.ev.post.separation[1])))
    println("Completed common cost ", common_pct, "%, separation amplitude ",amplitude)
    return (;all_rows,summaries,base_row)
end

settings=[(Float64(c),a) for a in (0.379135,0.15) for c in (0,5,10,15,20,25,30)]
runs=Vector{Any}(undef,length(settings))
@threads for i in eachindex(settings)
    runs[i]=common_profile(settings[i]...)
end
CSV.write(joinpath(OUT,"common_cost_baseline.csv"),[r.base_row for r in runs])
CSV.write(joinpath(OUT,"common_cost_profiles.csv"),
    sort(vcat((r.all_rows for r in runs)...);by=r->(r.sep_amplitude,r.common_pct_wage,r.mode,r.wedge_pct_wage)))
CSV.write(joinpath(OUT,"common_cost_tipping_points.csv"),vcat((r.summaries for r in runs)...))
