#!/usr/bin/env bash
# Compile a LaTeX file; run in the background by ,w in vim. Prints one summary line.
# The tipping_hoi write-up (story_memo/writeup_draft.tex) has its own build (catalogue figures linked in,
# built outside the repo): ~/.local/share/writeup-build/build.sh. Any other .tex file is compiled in its
# own folder: pdflatex, bibtex if it has a \bibliography, then pdflatex twice.
# A new ,w stops the running build (vim kills its whole process group, pdflatex included), so the latest save wins.
f="$1"
case "$f" in
  */story_memo/writeup_draft.tex)
    if [ -x "$HOME/.local/share/writeup-build/build.sh" ]; then
      exec "$HOME/.local/share/writeup-build/build.sh" "$f"
    fi ;;
  */si_revision/part3_draft/*.tex | */si_revision/part4_draft/*.tex)
    # 2026-12-15: drafts of SI sections are pieces of the supplement, with no preamble, so they cannot be
    # compiled alone. The folder's build.sh places the piece inside the live SI and builds that preview.
    # 2026-12-16: same for the Part 4 drafts (Sec. 4.6, model specifications).
    if [ -x "$(dirname "$f")/build.sh" ]; then
      exec "$(dirname "$f")/build.sh"
    fi ;;
esac

cd "$(dirname "$f")" || exit 1
name=$(basename "$f" .tex)
# 2026-12-13: one build of a file at a time (a run by hand and a ,w would otherwise share the .aux). The lock is held
# on fd 9, which pdflatex inherits, so it is released only when the last process of a build has exited. A run that
# was stopped by a newer ,w or crashed can leave a cut .aux, which stops every later run with "File ended while
# scanning use of \@newl@bel": the marker file below survives such a run, and the next build then deletes the .aux.
state="${XDG_RUNTIME_DIR:-/tmp}/texbuild"; mkdir -p "$state"
key=$(printf '%s' "$PWD/$name" | md5sum | cut -c1-16)
exec 9>"$state/$key.lock"
flock -w 120 9 || { echo "FAILED: another build of $name.tex held the lock for 2 minutes"; exit 1; }
[ -e "$state/$key.unfinished" ] && rm -f "$name.aux"
touch "$state/$key.unfinished"
run() { pdflatex -interaction=nonstopmode -halt-on-error "$name.tex" >/dev/null; }
if run \
   && { grep -q '^[^%]*\\bibliography{' "$name.tex" && bibtex "$name" >/dev/null; true; } \
   && run && run; then
  rm -f "$state/$key.unfinished"
  pages=$(pdfinfo "$name.pdf" 2>/dev/null | awk '/^Pages/{print $2}')
  echo "OK: $name.pdf, $pages pages, $(grep -c '^Overfull' "$name.log") overfull, $(grep -c 'undefined' "$name.log") undefined-ref lines"
else
  rc=$?
  [ $rc -gt 128 ] || rm -f "$state/$key.unfinished"   # a crash (signal) leaves a cut .aux: keep the marker
  echo "FAILED: $(grep -m1 -A2 '^!' "$name.log" | tr '\n' ' ')"
  exit 1
fi
