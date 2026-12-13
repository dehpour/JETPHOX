#~ FC = g95
AR = /usr/bin/ar
RANLIB = /usr/bin/ranlib
#
LIBFRAG = libfrag.a
LHAPDF_CONFIG ?= lhapdf-config
LHAPDF_CFLAGS = $(shell "$(LHAPDF_CONFIG)" --cflags)
LHAPDF_LIBS = $(shell "$(LHAPDF_CONFIG)" --ldflags)
VPATH = bfg:akk05:akk08:bfgw:bkk:dss:hkns: \
	kkp:kretzer:kkks08:aesss:dsv:eks98:eps08:eps09:nds: \
	fgs10:hkm01:hkn04:hkn07
FC         = g95
LINKER     = $(FC)
FFLAGS     = -g -fallow-argument-mismatch -std=legacy

%.o : %.f
	$(FC) -c -o $@ $(FFLAGS) $<
%.o : %.f90
	$(FC) -c -o $@ $(FFLAGS) $<

FRAGLIB = fragmentation.o ffakk.o akk.o akk08.o distribPert.o distribNonPert_setII.o distribNonPert_setI.o \
	locate_bfg.o polin2_bfg.o polint_bfg.o grille_had_charged.o locate_bfgw.o polin2_bfgw.o polint_bfgw.o bkk.o fDSS.o \
	hknsff07.o hknsff07v2.o kkp.o pkhff.o kkks08_D.o fint.o etafrag.o lambpar.o \
	nnff10_bridge.o

CALLFF = callff.o

all:	${LIBFRAG}

# NNFF1.0 (FF code 16yy) through LHAPDF6
nnff10_bridge.o: nnff10_bridge.cc
	$(CXX) -std=c++11 $(CXXFLAGS) $(LHAPDF_CFLAGS) -c -o $@ $<

${LIBFRAG}:	${FRAGLIB}
	${AR} rc ${LIBFRAG} $?
	${RANLIB} ${LIBFRAG}

callff: $(CALLFF) $(FRAGLIB)
	$(LINKER) $(LDFLAGS) -o callff.exe $^ $(LHAPDF_LIBS) -lstdc++
	
clean:
	rm -f ${LIBFRAG} ${FRAGLIB} *.mod
