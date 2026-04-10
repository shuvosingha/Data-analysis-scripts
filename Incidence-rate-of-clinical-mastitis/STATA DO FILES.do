** Import the data

import excel "D:\All works\Rukan Sir\Courses\Pre conference course\Time event data set_CM_18 feb.xlsx", sheet("Time event data") firstrow clear


** Describe the variables

describe
tabstat BCS Parity Stage_l Milk_y_l Part_d, by(FID) stats(mean sd count min max) columns(statistics)
tab FID

tabstat E_age Ex_age Follow_up , by(FID) stats(mean sd count min max) columns(statistics)
foreach var in Event_CM CMG1 CMG2 CMG3 CM_grade {
    tabulate `var'
}


** Incidence rate

stset Ex_date, id (AID) fail ( Event_CM) enter ( E_date) scale (365)
strate
strate FID

stset Ex_date, id (AID) fail (CM_grade) enter ( E_date) scale (365)
strate CM_grade

** Survival analysis

stset Follow_up, failure(Event_CM==1)
stset Follow_up, failure(Event_CM==1) scale(365)

sort AID
list in 1/5

sts list
sts list, at(30 45 60 90 120 180)

stdescribe
stsum
stvary

sts graph
sts graph, ci
sts graph, by( Stage_l )

sts graph, by( Stage_l ) risktable
sts graph, failure by( Stage_l ) risktable
sts graph, by( Stage_l ) ci


sts test Stage_l, logrank strata(FID) detail
sts list, by( Stage_l ) at(5(5)40)
sts test Stage_l, wilcoxon detail
sts test Stage_l, logrank detail

sts graph, cumhaz by( Stage_l )

sts graph, hazard by( Stage_l )
sts graph, hazard by( Stage_l ) ci

** Univariable association

tab BCS
recode BCS min/3=1 3.1/3.25=2 3.26/max=3, gen(bcs)
tab bcs

stset Ex_date, id (AID) fail (CM_grade) enter ( E_date) scale (365)
strate bcs

logistic Event_CM i.bcs
glm Event_CM i.bcs, family(bernoulli) link(logit)
meglm Event_CM i.bcs||FID:, family(bernoulli) link(logit)
estat ic

tab Parity
recode Parity 5/max=5, gen(parity)
tab parity
strate parity

strate Stage_l

logistic Event_CM i.parity
glm Event_CM i.parity, family(bernoulli) link(logit)
meglm Event_CM i.parity||FID:, family(bernoulli) link(logit)
estat ic

sum Milk_y_l, detail
recode Milk_y_l min/10=1 10.1/13=2 13.1/17=3 17/max=4, gen(my)
tab my
strate my

logistic Event_CM i.my
glm Event_CM i.my, family(bernoulli) link(logit)
meglm Event_CM i.my||FID:, family(bernoulli) link(logit)
estat ic

sum Part_d, detail
recode Part_d min/27=1 28/90=2 91/185=3 186/max=4, gen(dim)
tab dim

strate dim

logistic Event_CM i.dim
glm Event_CM i.dim, family(bernoulli) link(logit)
meglm Event_CM i.dim||FID:, family(bernoulli) link(logit)
estat ic

* Based on P largest to smallest

meglm Event_CM i.parity||FID:, family(bernoulli) link(logit)
meglm Event_CM i.bcs||FID:, family(bernoulli) link(logit)
meglm Event_CM i.dim||FID:, family(bernoulli) link(logit)
meglm Event_CM i.my||FID:, family(bernoulli) link(logit)

** Multivariable association

*DIM vs parity

meglm Event_CM i.dim||FID:, family(bernoulli) link(logit)
estimates store base

meglm Event_CM i.dim i.parity||FID:, family(bernoulli) link(logit)
estimates store extended

estimates table base extended, b se stats(N ll)


*DIM vs bcs

meglm Event_CM i.dim||FID:, family(bernoulli) link(logit)
estimates store base

meglm Event_CM i.dim i.bcs||FID:, family(bernoulli) link(logit)
estimates store extended

estimates table base extended, b se stats(N ll)


*DIM+BCS vs Parity

meglm Event_CM i.dim i.bcs||FID:, family(bernoulli) link(logit)
estimates store base

meglm Event_CM i.dim i.bcs i.parity||FID:, family(bernoulli) link(logit)
estimates store extended

estimates table base extended, b se stats(N ll)


*DIM+BCS vs milk yield

meglm Event_CM i.dim i.bcs||FID:, family(bernoulli) link(logit)
estimates store base

meglm Event_CM i.dim i.bcs i.my||FID:, family(bernoulli) link(logit)
estimates store extended

estimates table base extended, b se stats(N ll)


meglm Event_CM i.dim i.bcs i.my||FID:, family(bernoulli) link(logit)


meglm Event_CM i.dim i.my||FID:, family(bernoulli) link(logit)
meglm Event_CM i.dim i.my i.parity||FID:, family(bernoulli) link(logit)
meglm Event_CM i.dim i.my i.bcs||FID:, family(bernoulli) link(logit)


estat ic

estat icc

predict phat, mu
roctab Event_CM phat

logit Event_CM i.dim i.my
estat gof, group(10)

regress Event_CM i.dim i.my i.FID
vif


meglm Event_CM i.dim i.my||FID:, family(bernoulli) link(logit)
meglm, or



*Multinomial regression model*

mlogit CM_grade i.dim i.bcs i.my, baseoutcome(1) vce(cluster FID)


margins i.dim
marginsplot, title("Predicted Probabilities of CM Grades by DIM") noci


margins i.dim, predict(outcome(1))
marginsplot, title("Predicted Probability of CM Grade 1 by DIM")

margins i.dim, predict(outcome(2))
marginsplot, title("Predicted Probability of CM Grade 2 by DIM")

