	subroutine choiscale(p3,p4,cm,cmu,cmf,ichoi_scale,m,mu,mf)
c choice 6: scale = cm*sqrt(pt4^2 + mh^2), mh = mass of the observed hadron (from the fragmentation code xxyy, common/hadron/ih3).
	implicit real*8 (a-h,l-z)
	dimension p3(4),p4(4)
	external hadron_mass
	pt3 = dsqrt(p3(2)**2+p3(3)**2)
	pt4 = dsqrt(p4(2)**2+p4(3)**2)
	s1 = (pt3+pt4)
	s2 = dsqrt(pt3**2+pt4**2)
	s3 = dsqrt(2.d0*sca(p3,p4))
	s4 = pt4
	y3 = dlog((p3(1)+p3(4))/(p3(1)-p3(4)))*0.5d0
	y4 = dlog((p4(1)+p4(4))/(p4(1)-p4(4)))*0.5d0
	ystar = (y3-y4)*0.5d0
	s5 = pt4*dsqrt( (1.d0+dexp(-2.d0*dabs(ystar))/2.d0) )
	if (ichoi_scale.eq.1) then
	  m = s1*cm
	  mu = s1*cmu
	  mf = s1*cmf
	else if (ichoi_scale.eq.2) then
	  m = s2*cm
	  mu = s2*cmu
	  mf = s2*cmf
	else if (ichoi_scale.eq.3) then
	  m = s3*cm
	  mu = s3*cmu
	  mf = s3*cmf
	else if (ichoi_scale.eq.4) then
	  m = s4*cm
	  mu = s4*cmu
	  mf = s4*cmf
	else if (ichoi_scale.eq.5) then
	  m = s5*cm
	  mu = s5*cmu
	  mf = s5*cmf
	else if (ichoi_scale.eq.6) then
	  xmh = hadron_mass()
	  s6 = dsqrt(pt4**2+xmh**2)
	  m = s6*cm
	  mu = s6*cmu
	  mf = s6*cmf
	else
	  write(*,*) 'choiscale: unknown scale choice ',ichoi_scale
	  stop
	endif
	return
	end
c
c mass (GeV) of the hadron selected by the fragmentation code xxyy (found and printed at the first call only)
	double precision function hadron_mass()
	implicit real*8 (a-h,l-z)
	common/hadron/ih1,ih2,ih3,ih4
	logical first
	save first,xm
	data first/.true./
	if (first) then
	  first = .false.
	  iyy = mod(ih3,100)
	  if (iyy.eq.0) then
	    xm = 0.d0
	  else if (iyy.eq.10.or.iyy.eq.11.or.iyy.eq.13.or.
     #	    iyy.eq.14) then
	    xm = 0.13957039d0
	  else if (iyy.eq.12) then
	    xm = 0.1349768d0
	  else if (iyy.eq.20.or.iyy.eq.21.or.iyy.eq.24.or.
     #	    iyy.eq.25) then
	    xm = 0.493677d0
	  else if (iyy.eq.22.or.iyy.eq.23) then
	    xm = 0.497611d0
	  else if (iyy.ge.30.and.iyy.le.33) then
	    xm = 0.93827208816d0
	  else if (iyy.ge.40.and.iyy.le.43) then
c unidentified charged hadrons: pion mass
	    xm = 0.13957039d0
	    write(*,*) 'hadron_mass: h+-, using the pion mass'
	  else if (iyy.eq.50.or.iyy.eq.51.or.iyy.eq.80.or.
     #	    iyy.eq.81) then
	    xm = 1.115683d0
	  else if (iyy.eq.62) then
	    xm = 0.547862d0
	  else if (iyy.eq.90) then
	    xm = 2.01026d0
	  else if (iyy.eq.91) then
	    xm = 1.86484d0
	  else if (iyy.eq.92) then
	    xm = 1.86966d0
	  else
	    write(*,*) 'hadron_mass: no mass for hadron code ',iyy
	    stop
	  endif
	  write(*,*) 'scale choice 6: sqrt(pt^2+mh^2), ih3 =',ih3,
     #	  ' mh =',xm,' GeV'
	endif
	hadron_mass = xm
	return
	end
	
