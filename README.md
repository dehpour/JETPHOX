# [JETPHOX](https://lapth.cnrs.fr/PHOX_FAMILY/jetphox.html)

[JETPHOX 1.3.1_4](https://lapth.cnrs.fr/PHOX_FAMILY/jetphox.html) is the NLO pQCD Monte Carlo program of [PHOX family](https://lapth.cnrs.fr/PHOX_FAMILY) for inclusive prompt photons and single hadrons, with or without a jet, in p+p, p+A and A+A collisions.

## Changes

- **Build fixes** for current compilers (gfortran ≥ 10, perl ≥ 5.26):
  - `frag/Makefile`, `pdfa/Makefile`: `-fallow-argument-mismatch -std=legacy`.
  - `working/Makefile`: `root-config` from `PATH`.
  - `working/start.pl`: runs as `perl start.pl` (it finds its own `.pm` files); `${pt_max}D0` fix (needed when $\sqrt{s}/2$ is not an integer); `dssz` added so that nPDF code 10 (DSSZ) works; if the LHAPDF path in the parameter file does not exist (e.g. the default `/usr/local`), the one of `lhapdf-config` is used.
- **HTCondor** submission (`condor/`): one single-core job per parameter file, each in its own scratch copy, so many runs go in parallel (JETPHOX itself is single-threaded).
- **nNNPDF3.0 nuclear PDFs** through LHAPDF 6: nPDF code `12` (`pdfa/nnnpdf30_bridge.cc`, `pdfa/pdfa.f`). The nucleus is the one of H1/H2 (`aaazzz`, e.g. `004002` = $^4$He). JETPHOX takes the bound-proton/free-proton ratio of nNNPDF3.0 and applies it to its own proton PDF. Available $A$: 2, 4, 6, 9, 12, 14, 16, 27, 31, 40, 56, 64, 108, 119, 131, 184, 197, 208. NLO only, central member.
- **NNFF1.0 fragmentation functions** through LHAPDF 6: FF code `16yy` (`frag/nnff10_bridge.cc`, `frag/fragmentation.f`). Hadrons `yy`: 10, 11, 13, 14 for $\pi^\pm$; 20, 21, 24, 25 for $K^\pm$; 30, 31, 32, 33 for $p$, $\bar p$ (e.g. `1633` = $\bar p$); no $\pi^0$. LO or NLO following the H.O. flag, central member.
- **Scale choice 6**: $M = c_M\, m_T$, $\mu = c_\mu\, m_T$, $M_F = c_{M_F}\, m_T$ with $m_T = \sqrt{p_T^2 + m_h^2}$ (`src/miscel/choiscale.f`). The hadron mass $m_h$ is taken from the FF hadron code `yy` and printed at the start of the run. An unknown scale choice now stops the run.
- **Hadron mass in the kinematics** for AKK08 (`01yy`) and NNFF1.0 (`16yy`). The original JETPHOX builds the hadron like the photon, as a massless particle, for every FF set. AKK08 and NNFF1.0 were fitted with hadron-mass effects, so using them with a massless hadron is inconsistent at order $m_h^2/p_T^2$. For AKK08, which comes with the original JETPHOX (FF code 01), this is a bug of the original code; NNFF1.0 (added in this repository) is fixed in the same way. The effect: at low $p_T$ the cross section comes out too large, by a large factor for protons and kaons at $p_T$ of 1-2 GeV, while the effect is negligible for $p_T \gg m_h$. Here the massless hadron $\vec p\,'$ is given its mass in the hadronic c.m. frame (the frame of JETPHOX): it keeps its direction, and its size follows the variable $z$ the set was fitted with (`src/miscel/choiscale.f`, `src/histo/histo_selection_jet.f`):
  - AKK08, light-cone fraction: $|\vec p| = |\vec p\,'| - m_h^2/(4|\vec p\,'|)$ ([AKK08](https://arxiv.org/abs/0803.2768), eqs. 35-39).
  - NNFF1.0, energy fraction $z = 2E_h/\sqrt{s}$: $E_h = |\vec p\,'|$, i.e. $|\vec p| = \sqrt{|\vec p\,'|^2 - m_h^2}$ ([NNFF1.0](https://arxiv.org/abs/1706.07049), eqs. 2.2 and 2.4).

  The two definitions of $z$ differ at order $m_h^2/(s z^2)$, so each set gets its own. All other FF sets keep the massless hadron. Cuts and histograms use the true $p_T$ and rapidity of the hadron (histo output only). The true $p_T$ is lower than the massless one ($p_T' \le m_T$) and the rapidity moves towards 0 by at most $\ln(m_T/p_T)$, so generate a somewhat wider $p_T$ and $y$ range than the histograms. The frame is fixed, so the massive hadron depends only on the hadron momentum; a frame built from the final partons (as in an earlier version of this change) differs between a real event with an initial-state collinear parton and its collinear counterterm, which is not collinear safe at NLO.
- **AKK08 gluon FF for single charges**: for $\pi^+$, $\pi^-$, $K^+$, $K^-$, $p$, $\bar p$, $h^+$, $h^-$ (FF codes `0113`, `0114`, `0124`, `0125`, `0132`, `0133`, `0142`, `0143`) the original `AKK08wrap` (`frag/akk08/akk08.f`) never set the gluon FF, so the gluon took whatever value was in memory. This is a bug of the original code. The gluon FF is now half the charge-summed one (AKK08 has no gluon charge asymmetry). The charge-summed codes (e.g. `0131`) were not affected.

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
