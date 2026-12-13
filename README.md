# [JETPHOX](https://lapth.cnrs.fr/PHOX_FAMILY/jetphox.html)

[JETPHOX 1.3.1_4](https://lapth.cnrs.fr/PHOX_FAMILY/jetphox.html) is the NLO pQCD Monte Carlo program of [PHOX family](https://lapth.cnrs.fr/PHOX_FAMILY) for inclusive prompt photons and single hadrons, with or without a jet, in p+p, p+A and A+A collisions.

## Changes

- **Build fixes** for current compilers (gfortran ≥ 10, perl ≥ 5.26):
  - `frag/Makefile`, `pdfa/Makefile`: `-fallow-argument-mismatch -std=legacy`.
  - `working/Makefile`: `root-config` from `PATH`.
  - `working/start.pl`: runs as `perl start.pl` (it finds its own `.pm` files); `${pt_max}D0` fix (needed when $\sqrt{s}/2$ is not an integer); `dssz` added so that nPDF code 10 (DSSZ) works.
- **HTCondor** submission (`condor/`): one single-core job per parameter file, each in its own scratch copy, so many runs go in parallel (JETPHOX itself is single-threaded).

## Install

Needs gfortran (≥ 10), a C++ compiler, perl, [LHAPDF 6](https://lhapdf.hepforge.org) and [ROOT](https://root.cern), with `lhapdf-config` and `root-config` on `PATH`.

Build and run from `working/`:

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
