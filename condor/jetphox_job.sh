#!/bin/bash
# HTCondor job: one JETPHOX run in a private scratch copy of working/ and src/ (basesv5.1, frag, pdfa are linked to the install, read-only).
#
#   jetphox_job.sh <JETPHOX dir (absolute)> <parameter.indat> <param_histo.indat>
#
# The install is only read; at the end pawres/*<histo name>.root and the result<run>/ folder (jetphox.log, .bs grids) are copied back into it.

set -u
JP=$1
PFILE=$2
HFILE=$3

echo "*** host $(hostname), $(date)"
echo "*** JETPHOX=$JP  param=$PFILE  histo=$HFILE"

# environment: the setup script given with -s, else the one of the submitting shell
if [ -n "${JP_SETUP:-}" ]; then
    set +u; source "$JP_SETUP"; set -u
    if [ -n "${JP_LHAPDF_PREPEND:-}" ]; then
        export LHAPDF_DATA_PATH=$JP_LHAPDF_PREPEND:${LHAPDF_DATA_PATH:-}
    fi
fi
echo "*** LHAPDF_DATA_PATH=${LHAPDF_DATA_PATH:-}"

SCR=${_CONDOR_SCRATCH_DIR:-$(mktemp -d)}
W=$SCR/jp
mkdir -p "$W"
# Copy only what the job writes into (working/, src/: ~1 MB).
# basesv5.1/, frag/ and pdfa/ (~500 MB of grids) are only read once their libraries exist, so they are linked, not copied.
for lib in basesv5.1/libbases.a frag/libfrag.a pdfa/libpdfa.a; do
    [ -f "$JP/$lib" ] || { echo "*** ERROR: $JP/$lib missing (submit with condor/jetphox_submit.sh)"; exit 1; }
done
mkdir -p "$W/working" "$W/pawres"
( cd "$JP/working" && tar cf - --exclude='./result*' --exclude='./*.root' . ) \
    | ( cd "$W/working" && tar xf - ) || { echo "*** ERROR: copy of $JP/working failed"; exit 1; }
cp -r "$JP/src" "$W/" || { echo "*** ERROR: copy of $JP/src failed"; exit 1; }
for d in basesv5.1 frag pdfa; do ln -s "$JP/$d" "$W/$d"; done
echo "*** install copied to $W ($(du -sh "$W" | cut -f1)), $(date)"

cd "$W/working"
cp "$PFILE" job_parameter.indat || { echo "*** ERROR: cannot read $PFILE"; exit 1; }
cp "$HFILE" job_histo.indat || { echo "*** ERROR: cannot read $HFILE"; exit 1; }
RUN=$(grep -v '^#' job_parameter.indat | grep -m1 -v '^[[:space:]]*$' | tr -d '[:space:]')
HNAME=$(grep -v '^#' job_parameter.indat | grep -v '^[[:space:]]*$' | sed -n 2p | tr -d '[:space:]')
echo "*** run name $RUN, histo name $HNAME"
[ -n "$RUN" ] && [ -n "$HNAME" ] || { echo "*** ERROR: no run/histo name in $PFILE"; exit 1; }

perl start.pl --parameter job_parameter.indat --histo job_histo.indat > build_$RUN.log 2>&1
# start.pl always writes the run script run<run>.exe; the program itself is onehad<run>.exe (hadrons) or onephot<run>.exe (photons)
if [ ! -x "run$RUN.exe" ] || { [ ! -x "onehad$RUN.exe" ] && [ ! -x "onephot$RUN.exe" ]; }; then
    echo "*** ERROR: the JETPHOX program was not built, end of build_$RUN.log:"; tail -50 build_$RUN.log; exit 1
fi
t0=$(date +%s)
./run$RUN.exe
rc=$?
echo "*** run$RUN.exe exit code $rc, $(( $(date +%s) - t0 )) s"

# copy back (older outputs are kept with an _old suffix)
n=0
for f in "$W"/pawres/*"$HNAME".root; do
    [ -f "$f" ] || continue
    dst=$JP/pawres/$(basename "$f")
    [ -f "$dst" ] && mv "$dst" "$dst"_old
    cp "$f" "$dst" && echo "*** copied $dst" && n=$((n+1))
done
if [ -d "result$RUN" ]; then
    [ -d "$JP/working/result$RUN" ] && mv "$JP/working/result$RUN" "$JP/working/result${RUN}_old_$(date +%s)"
    cp -r "result$RUN" "$JP/working/" && cp build_$RUN.log "$JP/working/result$RUN/"
    for l in result$RUN/*/jetphox.log; do echo "=== $l (tail)"; tail -20 "$l"; done
fi
[ $n -eq 0 ] && { echo "*** ERROR: no ROOT file *$HNAME.root"; exit 1; }
exit $rc
