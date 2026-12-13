// nNNPDF3.0 nuclear PDFs for JETPHOX, read with LHAPDF 6 (nPDF code 12).
// Called from pdfa.f (subroutine pdfa_nnnpdf30).

#include "LHAPDF/LHAPDF.h"
#include <iostream>
#include <string>

// Name of the nNNPDF3.0 bound-proton set for mass number A ("" if there is none).
static std::string nucleus_name(int a)
{
    if (a == 2) return "D2";
    if (a == 4) return "He4";
    if (a == 6) return "Li6";
    if (a == 9) return "Be9";
    if (a == 12) return "C12";
    if (a == 14) return "N14";
    if (a == 16) return "O16";
    if (a == 27) return "Al27";
    if (a == 31) return "A31";
    if (a == 40) return "Ca40";
    if (a == 56) return "Fe56";
    if (a == 64) return "Cu64";
    if (a == 108) return "Ag108";
    if (a == 119) return "Sn119";
    if (a == 131) return "Xe131";
    if (a == 184) return "W184";
    if (a == 197) return "Au197";
    if (a == 208) return "Pb208";
    return "";
}

// Fortran: call jetphox_nnnpdf30(a, x, q, fa, fp, ierr)
// Returns x*f(x,Q) of the bound proton (fa) and of the free proton (fp) for the flavours -5..5 (0 = gluon, 1 = d, 2 = u, negative = antiquarks).
// ierr = 0 if everything went well.
extern "C" void jetphox_nnnpdf30_(int* a, double* x, double* q, double* fa, double* fp, int* ierr)
{
    static LHAPDF::PDF* proton = 0;      // free-proton set, read only once
    static LHAPDF::PDF* bound[209] = {}; // bound-proton set of each A, read only once

    *ierr = 1;
    std::string name = nucleus_name(*a);
    if (name == "") {
        std::cerr << "pdfa: no nNNPDF3.0 set for A = " << *a << std::endl;
        return;
    }
    try {
        if (proton == 0) proton = LHAPDF::mkPDF("nNNPDF30_nlo_as_0118_p", 0);
        if (bound[*a] == 0) bound[*a] = LHAPDF::mkPDF("nNNPDF30_nlo_as_0118_p_" + name, 0);
    } catch (std::exception& error) {
        std::cerr << "pdfa: nNNPDF3.0: " << error.what() << std::endl;
        return;
    }
    for (int flavour = -5; flavour <= 5; flavour++) {
        int id = flavour;
        if (flavour == 0) id = 21; // LHAPDF number of the gluon
        fa[flavour + 5] = bound[*a]->xfxQ(id, *x, *q);
        fp[flavour + 5] = proton->xfxQ(id, *x, *q);
    }
    *ierr = 0;
}
