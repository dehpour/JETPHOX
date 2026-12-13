// NNFF1.0 fragmentation functions for JETPHOX, read with LHAPDF 6 (FF code 16yy).
// Called from fragmentation.f (subroutine frag_nnff10).

#include "LHAPDF/LHAPDF.h"
#include <iostream>
#include <string>

// NNFF1.0 set for the JETPHOX hadron code yy ("" if there is none).
// factor = 0.5 for the codes that ask for (h+ + h-)/2.
static std::string hadron_name(int yy, double& factor)
{
    factor = 1.0;
    if (yy == 10) { factor = 0.5; return "PIsum"; } // (pi+ + pi-)/2
    if (yy == 11) return "PIsum";                    // pi+ + pi-
    if (yy == 13) return "PIp";                      // pi+
    if (yy == 14) return "PIm";                      // pi-
    if (yy == 20) { factor = 0.5; return "KAsum"; } // (K+ + K-)/2
    if (yy == 21) return "KAsum";                    // K+ + K-
    if (yy == 24) return "KAp";                      // K+
    if (yy == 25) return "KAm";                      // K-
    if (yy == 30) { factor = 0.5; return "PRsum"; } // (p + pbar)/2
    if (yy == 31) return "PRsum";                    // p + pbar
    if (yy == 32) return "PRp";                      // p
    if (yy == 33) return "PRm";                      // pbar
    return "";
}

// Fortran: call jetphox_nnff10(yy, iorder, z, q, ff, ierr)
// iorder = 0 for LO, 1 for NLO.
// Returns z*D(z,Q) for the partons -5..5 (0 = gluon, 1 = d, 2 = u, negative = antiquarks).
// ierr = 0 if everything went well.
extern "C" void jetphox_nnff10_(int* yy, int* iorder, double* z, double* q, double* ff, int* ierr)
{
    static LHAPDF::PDF* sets[100][2] = {}; // set of each hadron and order, read only once

    *ierr = 1;
    double factor;
    std::string name = hadron_name(*yy, factor);
    if (name == "" || *yy < 0 || *yy > 99) {
        std::cerr << "frag_nnff10: NNFF1.0 has no hadron code " << *yy << std::endl;
        return;
    }
    if (*iorder != 0 && *iorder != 1) {
        std::cerr << "frag_nnff10: iorder must be 0 (LO) or 1 (NLO)" << std::endl;
        return;
    }
    try {
        if (sets[*yy][*iorder] == 0) {
            std::string order = "_nlo";
            if (*iorder == 0) order = "_lo";
            sets[*yy][*iorder] = LHAPDF::mkPDF("NNFF10_" + name + order, 0);
        }
    } catch (std::exception& error) {
        std::cerr << "frag_nnff10: " << error.what() << std::endl;
        return;
    }
    for (int parton = -5; parton <= 5; parton++) {
        int id = parton;
        if (parton == 0) id = 21; // LHAPDF number of the gluon
        ff[parton + 5] = factor * sets[*yy][*iorder]->xfxQ(id, *z, *q);
    }
    *ierr = 0;
}
