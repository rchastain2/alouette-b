# Alouette-B

[Alouette](https://codeberg.org/rchastain/alouette) chess program rewritten for the [Blaise](https://github.com/graemeg/blaise) compiler.

## Compiler version

The sources are compiled with Blaise 0.16.1.

The `blaise` command is expected to be a wrapper script which runs the compiler of the tree named by the `BLAISE_TREE` environment variable:

```bash
#!/bin/bash

COMPILER=$HOME/apps/blaise/${BLAISE_TREE:-git}/compiler/target/blaise

if [ ! -x "$COMPILER" ]; then
  echo "[ERROR] Cannot find $COMPILER (run bootstrap.sh)" >&2
  exit 1
fi

exec "$COMPILER" "$@"
```

`Makefile` and `tutorial/Makefile` set `BLAISE_TREE` to `0.16.1` unless it is already defined. To use another tree, give it on the command line or in the environment:

```sh
make                      # Blaise 0.16.1
make BLAISE_TREE=git      # development branch
make -B BLAISE_TREE=git   # rebuild everything, even if up to date
```

When calling the compiler directly, set the variable yourself:

```sh
BLAISE_TREE=0.16.1 blaise --source perftdemo.pas --output perftdemo --unit-path ..
```

The compiler needs a `blaise.cfg` file next to its binary, giving the path of the standard library (units such as `ClassicPascalTypes` and `StrUtils`). The release binary comes with one. For a compiler built from the sources, copy `compiler/src/main/resources/blaise.cfg` into `compiler/target/`.

## Building the engine

```sh
make                      # build alouette
make clean; make -B BITASM=1  # use the x86-64 POPCNT and BSF instructions (unit BitAsm)
make doc                  # HTML documentation in html-doc/
make clean                # remove object files
make distclean            # also remove the engine and the documentation
```

Run `make clean` and give `-B` when switching `BITASM` on or off: Blaise reuses the existing object files even when the defined symbols change, so without `make clean` the engine would silently keep the units compiled the other way; `-B` is needed because the engine itself still looks up to date.

The engine is linked dynamically against the C library (`--dynamic`). The static binary that Blaise builds by default uses the byte-by-byte `memcpy` and `memset` of the Blaise runtime, which makes perft about 40% slower.
