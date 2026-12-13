# [JETPHOX](https://lapth.cnrs.fr/PHOX_FAMILY/jetphox.html)

[JETPHOX 1.3.1_4](https://lapth.cnrs.fr/PHOX_FAMILY/jetphox.html) is the NLO pQCD Monte Carlo program of [PHOX family](https://lapth.cnrs.fr/PHOX_FAMILY) for inclusive prompt photons and single hadrons, with or without a jet, in p+p, p+A and A+A collisions.

## Changes

- **Build fixes** for current compilers (gfortran ≥ 10, perl ≥ 5.26):
  - `frag/Makefile`, `pdfa/Makefile`: `-fallow-argument-mismatch -std=legacy`.
  - `working/Makefile`: `root-config` from `PATH`.
  - `working/start.pl`: runs as `perl start.pl` (it finds its own `.pm` files); `${pt_max}D0` fix (needed when $\sqrt{s}/2$ is not an integer); `dssz` added so that nPDF code 10 (DSSZ) works.
- **HTCondor** submission (`condor/`): one single-core job per parameter file, each in its own scratch copy, so many runs go in parallel (JETPHOX itself is single-threaded).
- **nNNPDF3.0 nuclear PDFs** through LHAPDF 6: nPDF code `12` (`pdfa/nnnpdf30_bridge.cc`, `pdfa/pdfa.f`). The nucleus is the one of H1/H2 (`aaazzz`, e.g. `004002` = $^4$He). JETPHOX takes the bound-proton/free-proton ratio of nNNPDF3.0 and applies it to its own proton PDF. Available $A$: 2, 4, 6, 9, 12, 14, 16, 27, 31, 40, 56, 64, 108, 119, 131, 184, 197, 208. NLO only, central member.
- **NNFF1.0 fragmentation functions** through LHAPDF 6: FF code `16yy` (`frag/nnff10_bridge.cc`, `frag/fragmentation.f`). Hadrons `yy`: 10, 11, 13, 14 for $\pi^\pm$; 20, 21, 24, 25 for $K^\pm$; 30, 31, 32, 33 for $p$, $\bar p$ (e.g. `1633` = $\bar p$); no $\pi^0$. LO or NLO following the H.O. flag, central member.
- **Scale choice 6**: $M = c_M\, m_T$, $\mu = c_\mu\, m_T$, $M_F = c_{M_F}\, m_T$ with $m_T = \sqrt{p_T^2 + m_h^2}$ (`src/miscel/choiscale.f`). The hadron mass $m_h$ is taken from the FF hadron code `yy` and printed at the start of the run. An unknown scale choice now stops the run.

## Install

Needs gfortran (≥ 10), a C++ compiler, perl, [LHAPDF 6](https://lhapdf.hepforge.org) and [ROOT](https://root.cern), with `lhapdf-config` and `root-config` on `PATH`.

For nPDF code 12, download the nNNPDF3.0 sets once into a folder of your choice (`<sets>`): the free proton `p` plus the nuclei you need (here $^4$He and $^{208}$Pb). Then add the folder to the LHAPDF search path (needed in every new shell):

```bash
cd <sets>
for s in p p_He4 p_Pb208; do wget -qO- https://data.nnpdf.science/nNNPDF30/pdfs/releases/nNNPDF30_nlo_as_0118/nNNPDF30_nlo_as_0118_$s.tar.gz | tar xz; done
export LHAPDF_DATA_PATH=<sets>:$LHAPDF_DATA_PATH
```

Then build and run from `working/`:

```bash
sed -i "s|^/usr/local\$|$(lhapdf-config --prefix)|" parameter.indat   # LHAPDF path
perl start.pl          # builds everything, default card: p+p, CT10
./runlhc.exe
```

The ROOT histograms are written to `pawres/`. If this JETPHOX was already built before these changes, run `make clean` in `working/` first.

## HTCondor

From `working/`, in the same environment:

```bash
../condor/jetphox_submit.sh run1.indat run2.indat ...
```

The libraries are built or updated before submitting; each job builds its own executable, so nothing has to be compiled by hand. Every parameter file needs its own run name and histo name.
