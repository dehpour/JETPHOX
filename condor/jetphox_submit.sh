#!/bin/bash
# Submit JETPHOX runs to HTCondor: one job per parameter file.
#
#   condor/jetphox_submit.sh [-s SETUP] [-f FLAVOUR] [-g GROUP] [-H param_histo.indat] p1.indat [p2.indat ...]
#
#   -s SETUP     script that each job sources to set up its environment (default: the jobs get the environment of this shell)
#   -f FLAVOUR   +JobFlavour of the jobs, if the pool uses it (e.g. workday at CERN)
#   -g GROUP     HTCondor accounting group (default: none)
#   -H FILE      histogram file for all jobs (default: working/param_histo.indat)
#
# Run it in the environment used for the build (compilers, LHAPDF, ROOT, LHAPDF_DATA_PATH).
# The libraries (basesv5.1, frag, pdfa) are built or updated here first; each job then builds its own executable in a scratch copy of working/ and src/.
# Every parameter file needs its own run name and histo name (1st, 2nd entries).
# Output: pawres/ggo<histo name>.root and working/result<run>/, logs in condor/logs/.

FLAV=
SETUP=
GROUP=
HISTO=
while getopts "s:f:g:H:" o; do
    case $o in
        s) SETUP=$OPTARG ;;
        f) FLAV=$OPTARG ;;
        g) GROUP=$OPTARG ;;
        H) HISTO=$OPTARG ;;
        *) sed -n '2,14p' "$0"; exit 1 ;;
    esac
done
shift $((OPTIND-1))
if [ $# -lt 1 ]; then sed -n '2,14p' "$0"; exit 1; fi

HERE=$(cd "$(dirname "$0")" && pwd)
JP=$(cd "$HERE/.." && pwd)
[ -n "$HISTO" ] || HISTO=$JP/working/param_histo.indat
HISTO=$(readlink -f "$HISTO")
[ -f "$HISTO" ] || { echo "ERROR: histo file $HISTO not found"; exit 1; }
command -v lhapdf-config > /dev/null || { echo "ERROR: lhapdf-config not found, set up the environment first"; exit 1; }

# 1st / 2nd non-comment lines of a parameter file = run name / histo name
entry() { grep -v '^#' "$1" | grep -v '^[[:space:]]*$' | sed -n "$2p" | tr -d '[:space:]'; }

mkdir -p "$HERE/logs"
tag=jetphox_$(date +%Y%m%d_%H%M%S)
list=$HERE/logs/$tag.list
: > "$list"
names=" "
for p in "$@"; do
    p=$(readlink -f "$p")
    [ -f "$p" ] || { echo "ERROR: $p not found"; exit 1; }
    n=$(entry "$p" 1); h=$(entry "$p" 2)
    [[ $n =~ ^[A-Za-z0-9_]+$ ]] || { echo "ERROR: bad run name '$n' in $p"; exit 1; }
    [[ $h =~ ^[A-Za-z0-9_]+$ ]] || { echo "ERROR: bad histo name '$h' in $p"; exit 1; }
    case $names in *" r:$n "*) echo "ERROR: run name $n used twice"; exit 1 ;; esac
    case $names in *" h:$h "*) echo "ERROR: histo name $h used twice (same ROOT file)"; exit 1 ;; esac
    names="${names}r:$n h:$h "
    # the job reads this copy, so later edits of p do not change it
    cp "$p" "$HERE/logs/$tag.$n.indat"
    echo "$HERE/logs/$tag.$n.indat $n" >> "$list"
done
cp "$HISTO" "$HERE/logs/$tag.histo.indat"

# build or update the libraries once here (make does nothing if they are up to date); the jobs only link against them
echo "Building the libraries (log: $HERE/logs/$tag.build.log)"
if ! ( cd "$JP/working" && make bases fraglib npdflib PATHLHAPDF="$(lhapdf-config --prefix)" ) \
        > "$HERE/logs/$tag.build.log" 2>&1; then
    tail -30 "$HERE/logs/$tag.build.log"; echo "ERROR: library build failed"; exit 1
fi
for lib in basesv5.1/libbases.a frag/libfrag.a pdfa/libpdfa.a; do
    [ -f "$JP/$lib" ] || { echo "ERROR: $JP/$lib was not built, see the build log"; exit 1; }
done

if [ -n "$SETUP" ]; then
    SETUP=$(readlink -f "$SETUP")
    [ -f "$SETUP" ] || { echo "ERROR: setup script $SETUP not found"; exit 1; }
fi
sub=$HERE/logs/$tag.sub
{
cat <<EOS
universe        = vanilla
executable      = $HERE/jetphox_job.sh
arguments       = $JP \$(pfile) $HERE/logs/$tag.histo.indat
request_cpus    = 1
request_memory  = 2000
should_transfer_files = YES
when_to_transfer_output = ON_EXIT
initialdir      = $HERE/logs
output          = $HERE/logs/$tag.\$(run).out
error           = $HERE/logs/$tag.\$(run).err
log             = $HERE/logs/$tag.\$(ClusterId).log
EOS
if [ -n "$SETUP" ]; then
    echo "getenv          = False"
    echo "environment     = \"JP_SETUP=$SETUP JP_LHAPDF_PREPEND=${LHAPDF_DATA_PATH:-}\""
else
    echo "getenv          = True"
fi
[ -n "$FLAV" ] && echo "+JobFlavour     = \"$FLAV\""
[ -n "$GROUP" ] && echo "+AccountingGroup = \"$GROUP\""
echo "queue pfile, run from $list"
} > "$sub"

echo "Submitting $(wc -l < "$list") job(s), 1 core each${FLAV:+, flavour $FLAV}${GROUP:+, group $GROUP}:"
awk '{print "   " $2}' "$list"
condor_submit "$sub"
