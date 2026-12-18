# In the linear-utility specification, a recipient work cost equal to the
# Supplement shifts both state payoffs by the same amount relative to the
# benefit-on case. Test the resulting observational equivalence in transitions.
using Printf
model = isempty(ARGS) ? joinpath(
    raw"C:\Users\OEM\Documents\GitHub\TVHENZ\e61 Projects\COVID Aust NZ\SAM",
    "16_three_agent_toy_model.jl") : abspath(ARGS[1])
include(model)
s = ModelSpec16()
for (name,mu_pre,mu_post,lambda,wedge,p0,p1) in [
    ("zero_wedge",0.054131570341462786,0.050223054583037594,0.006664700023398441,
     0.0,0.047959940628838384,0.3791350003371887),
    ("free_wedge",0.05411206545545404,0.04928133215306172,0.0066737012460425325,
     -0.04226861114157267,0.047958807374333064,0.3766554428382465)]
    sep=SeparationParams16(base=p0,amp=p1)
    p=CalibrationParams16(mu_pre=mu_pre,kappa=1.0,mu_post=mu_post,common_sep_shock=lambda,
        nz_work_cost_diff=wedge,sep=sep)
    pre=pre_environment16(p,s)
    on=post_environment16(p,s)
    increment=benefit_post16(s)-benefit_pre16(s)
    replacement=Environment16(mu=mu_post,kappa=1.0,benefits=(benefit_pre16(s),0.0,0.0),
        work_costs=(increment,0.0,wedge),common_sep_shock=lambda)
    a=simulate_path16(pre,on,sep,s)
    b=simulate_path16(pre,replacement,sep,s)
    err=maximum(maximum(abs,a[!,col]-b[!,col]) for col in
        (:find_AB,:sep_AB,:find_A0,:sep_A0,:find_NZ,:sep_NZ,:search_AB,:accept_AB))
    @assert err<1e-10
    @printf("%s: a recipient work cost of %.2f%% of wages exactly replaces the Supplement in transition paths (max error %.3g)\n",
        name,100*increment/s.wage,err)
end
