# Independently bracket the cost using the author's unchanged solver and fit.
include(joinpath(@__DIR__,"..","..","..","model16_sensitivity","run_sensitivity.jl"))
s=ModelSpec16()
for common_share in (0.0,0.20,0.30)
    c=common_share*s.wage
    f=fit(s,copy(BASE_X);nz=0.0,common_cost=c,starts=3)
    gap(w)=evaluate(f.x,s;nz=0.0,common_cost=c,recipient=w*s.wage)
    getf(e)=100e.pred[(:finding,:main,:interaction)]
    getsep(e)=100e.pred[(:separation,:main,:interaction)]
    a,b=0.0,0.60
    @assert getf(gap(a)) > -1.71 > getf(gap(b))
    for _ in 1:28
        m=(a+b)/2
        if getf(gap(m)) > -1.71
            a=m
        else
            b=m
        end
    end
    m=(a+b)/2
    q=gap(m)
    println("common, loss, threshold, finding, separation = ",(100common_share,f.loss,100m,getf(q),getsep(q)))
end
