# Run with original Model 16 path and a writable job results directory.
using Printf
include(joinpath(@__DIR__,"..","..","..","model16_sensitivity","run_sensitivity.jl"))

s=ModelSpec16()
amp=0.379135
for c in (0.,10.,20.,25.,30.)
    seed=copy(BASE_X)
    seed[7]=invbounded16(amp,BOUNDS[7]...)
    cc=c*s.wage/100
    f=fit(s,seed;nz=0.,common_cost=cc,starts=3)
    @assert f.converged
    function at(w)
        e=evaluate(f.x,s;nz=0.,recipient=w*s.wage/100,common_cost=cc)
        find=100*e.pred[(:finding,:main,:interaction)]
        sep=100*e.pred[(:separation,:main,:interaction)]
        return (wedge_pct_wage=w,main_find_pp=find,main_sep_pp=sep),f.x
    end
    grid=first.(at.(-60.:2.:60.))
    for target in (-1.71,-1.69,-1.48,-3.32,-0.10)
        fitpt=threshold(grid,at,:main_find_pp,target)
        print(c," ",f.loss," ",target," ")
        isnothing(fitpt) ? println("no solution") : println(fitpt)
    end
end
