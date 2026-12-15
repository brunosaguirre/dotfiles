function hermes --description 'hermes, with the vt16 skin on the Linux console'
    # On a Linux VT the console owns a fixed 16-slot ANSI palette, so rich-hex
    # skins land on the wrong slots — force vt16 there. Everywhere else keep the
    # skin last used outside a console (remembered in ~/.hermes/skin-graphical).
    set -l state $HOME/.hermes/skin-graphical
    set -l cfg $HOME/.hermes/config.yaml

    set -l active (rg -m1 --no-filename '^\s+skin:\s*\S+' $cfg 2>/dev/null | string replace -rf '^\s*skin:\s*' '')

    set -l console 0
    if test "$TERM" = linux
        set console 1
    else if set -q TMUX
        # inside tmux the VT shows up as the client terminal, not $TERM
        if test (tmux display-message -p '#{client_termname}' 2>/dev/null) = linux
            set console 1
        end
    end

    set -l want
    if test $console = 1
        set want vt16
    else if test -n "$active"; and test "$active" != vt16
        # pick up skins chosen with /skin or `hermes skin use` in a real terminal
        set want $active
        echo $active > $state
    else if test -f $state
        set want (string trim < $state)
    else
        set want poseidon
    end

    if test -n "$want"; and test "$want" != "$active"
        command hermes skin use $want >/dev/null
    end

    # Native ML thread caps for the Hindsight daemon's torch pools. The profile
    # .env cannot carry these: hindsight_embed only forwards HINDSIGHT_* keys to
    # the daemon and copies the rest of os.environ, so the cap has to sit in the
    # parent environment. i7-7820HQ = 4 physical / 8 logical cores, no usable
    # GPU; Hindsight runs 4 concurrent reranker workers, and torch's default of
    # 4 intra-op threads each means 16 compute threads on 4 cores. Measured on
    # the real rerank workload (220 candidates, 4 workers): 4/worker 6.36s,
    # 2/worker 5.41s, 1/worker 5.54s -> 2 per worker = 8 threads total.
    for _v in OMP_NUM_THREADS OPENBLAS_NUM_THREADS MKL_NUM_THREADS NUMEXPR_NUM_THREADS
        set -q $_v; or set -gx $_v 2
    end

    command hermes $argv
end
