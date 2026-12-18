# Allow the weakly disciplined separation amplitude to vary and look for
# an exact no-Supplement fit to both held-out recipient DiDs.
include("run_sensitivity.jl")
s=ModelSpec16()
function match_finding(amplitude)
    seed=copy(BASE_X)
    seed[7]=invbounded16(amplitude,BOUNDS[7]...)
    f=fit(s,seed;nz=0.0,starts=3)
    at(w)=merge(f,(ev=evaluate(f.x,s;nz=0.0,recipient=w*s.wage/100),))
    lo,hi=0.0,60.0
    finding(w)=100*at(w).ev.pred[(:finding,:main,:interaction)]
    @assert finding(lo)>-1.71>finding(hi)
    for _ in 1:30
        mid=(lo+hi)/2
        if finding(mid)>-1.71
            lo=mid
        else
            hi=mid
        end
    end
    w=(lo+hi)/2
    return row(at(w),s,0.0,w*s.wage/100,w,"joint_exact","recipient")
end
function both(target)
    lo,hi=0.01,0.5
    @assert match_finding(lo).main_sep_pp < target < match_finding(hi).main_sep_pp
    for _ in 1:15
        mid=(lo+hi)/2
        if match_finding(mid).main_sep_pp<target
            lo=mid
        else
            hi=mid
        end
    end
    r=match_finding((lo+hi)/2)
    @assert abs(r.main_sep_pp-target)<0.002
    @assert abs(r.main_find_pp+1.71)<1e-6
    return merge(r,(separation_target_pp=target,))
end
results=[both(3.72),both(2.60)]
CSV.write(joinpath(OUT,"joint_recipient_exact.csv"),results)
println(results)
