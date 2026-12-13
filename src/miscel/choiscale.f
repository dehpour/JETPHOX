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
	  write(*,*) 'hadron mass: ih3 =',ih3,' mh =',xm,' GeV'
	endif
	hadron_mass = xm
	return
	end
	
c
c how the hadron mass is put in the kinematics, fixed by the FF set (FF code xxyy, common/hadron/ih3):
c   1 = AKK08 (xx = 01): z is the light-cone fraction; 2 = NNFF1.0 (xx = 16): z is the energy fraction; 0 = all other sets and photons: massless hadron (original JETPHOX)
c Each set is used with the treatment it was fitted with. The choice is printed at the first call.
	function imass_kind()
	implicit real*8 (a-h,l-z)
	common/hadron/ih1,ih2,ih3,ih4
	logical first
	save first,imode
	data first/.true./
	if (first) then
	  first = .false.
	  ixx = ih3/100
	  iyy = mod(ih3,100)
	  imode = 0
	  if (iyy.ne.0.and.ixx.eq.1) imode = 1
	  if (iyy.ne.0.and.ixx.eq.16) imode = 2
	  if (imode.eq.0) write(*,*) 'massless hadron kinematics'
	  if (imode.eq.1) write(*,*) 'hadron mass kinematics: AKK08'
	  if (imode.eq.2) write(*,*) 'hadron mass kinematics: NNFF1.0'
	endif
	imass_kind = imode
	return
	end
c
c give the hadron its mass (called in gfill when imass_kind() is not 0), with every scale choice.
c JETPHOX makes a massless hadron p'. In the hadronic c.m. frame (the frame of JETPHOX) the massive hadron p keeps the
c direction of p'; its size depends on the meaning of the FF variable z:
c   AKK08 (Nucl. Phys. B803 (2008) 42, eqs. 35-39), light-cone fraction: 2|p'| = |p| + E, so |p| = |p'| - mh^2/(4|p'|)
c   NNFF1.0 (Eur. Phys. J. C77 (2017) 516, eq. 2.4), energy fraction: E = |p'|, so |p| = sqrt(|p'|^2 - mh^2)
c The frame is fixed, so the result depends only on the hadron momentum: real and collinear-subtraction events with the
c same hadron get the same massive hadron (a frame built from the final partons would differ between a real event with
c an initial-state collinear parton and its counterterm, which is not collinear safe at NLO).
c The event weight is not changed: filling the histograms with the massive pt and y gives the Jacobian (for AKK08 this is the factor 1/R^2 of eq. 38).
c If the parton is too soft to make a hadron of mass mh, pt = -1 is returned, so the event fails the pt cut.
c in : pt, y = massless hadron in the hadronic c.m. frame
c out: pt, y = transverse momentum and true rapidity of the massive hadron
	subroutine hadron_mass_kin(pt,y)
	implicit real*8 (a-h,l-z)
	external hadron_mass,imass_kind
	xm = hadron_mass()
	if (xm.eq.0.d0) return
c massless hadron: its rapidity is its pseudorapidity
	pabs = pt*dcosh(y)
c size of the momentum of the massive hadron
	if (imass_kind().eq.1) then
	  pnew = pabs - xm**2/(4.d0*pabs)
	else
	  pnew = pabs**2 - xm**2
	  if (pnew.gt.0.d0) pnew = dsqrt(pnew)
	endif
	if (pnew.le.0.d0) then
	  pt = -1.d0
	  return
	endif
c massive hadron, same direction as the massless one
	pt = pt*pnew/pabs
	pz = pt*dsinh(y)
	xmt = dsqrt(pt**2+xm**2)
c true rapidity
	y = dlog((pz+dsqrt(pz**2+xmt**2))/xmt)
	return
	end
