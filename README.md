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

`tutorial/Makefile` sets `BLAISE_TREE` to `0.16.1` unless it is already defined. To use another tree, give it on the command line or in the environment:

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
