	subroutine further_param(ptgamma_min,ymax,ymin,algorithm,
     #	r_kt,r_c,r_sep,merging,acceptance,ptjet_max,
     #	ptjet_min,yjet_max,yjet_min)
	implicit real*8 (a-h,l-z)
	character*2 algorithm,merging,acceptance
	ptgamma_min = 30.0
	ymax = 2.5
	ymin = -2.5
	algorithm = 'kt'
	merging = 'sn'
	acceptance = 'gp'
	r_kt = 0.4
	r_c = 0.7
	r_sep = 1.4
	ptjet_max = 1000.
	ptjet_min = 30.
	yjet_max = 2.37
	yjet_min = -2.37
	return
	end
