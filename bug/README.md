# Blaise compiler bugs

Bugs found while porting Alouette to Blaise. Each directory holds a minimal example, whose header describes the bug, gives the build commands, and the expected and actual outputs.

| Bug | Description | Found with | Status |
|---|---|---|---|
| [bug1](bug1/bug1.pas) | Writing into an array result after passing it by reference causes a segmentation fault | 0.16.0-SNAPSHOT | fixed (verified with 0.16.1) |
| [bug2](bug2/bug2.pas) | A unit with an array type indexed by boolean cannot be imported from its object file | 0.16.0-SNAPSHOT | fixed (verified with 0.16.1) |
| [bug3](bug3/bug3.pas) | Assignment to the result of the enclosing function in a nested procedure is lost | 0.16.0-SNAPSHOT | fixed (verified with 0.16.1) |
| [bug4](bug4/bug4.pas) | Default parameter values are ignored in nested procedures | 0.16.0-SNAPSHOT | open (still present in 0.16.1) |
| [bug5](bug5/bug5.pas) | A set literal passed to a nested procedure makes code generation fail | 0.16.0-SNAPSHOT | fixed (verified with 0.16.1) |
| [bug6](bug6/bug6.pas) | The interface uses clause takes precedence over the implementation uses clause | 0.16.0-SNAPSHOT | fixed (verified with 0.16.1) |
| [bug7](bug7/bug7.pas) | A typed constant of a named array type is rejected when its first element is an expression, such as a negative number | 0.16.1 | open (still present in 0.16.1) |
| [bug8](bug8/bug8.pas) | Overloaded nested procedures produce a duplicate assembler label | 0.16.1 | open (still present in 0.16.1) |
| [bug9](bug9/bug9.pas) | Performance: a const record parameter is copied on entry, local arrays are cleared on each call, and the static runtime copies memory one byte at a time | 0.16.1 | open (still present in 0.16.1) |

The examples are compiled with the tree selected by `BLAISE_TREE` (see the [main README](../README.md)), for example:

```sh
cd bug1
BLAISE_TREE=0.16.1 blaise --source bug1.pas --output bug1
./bug1
```

Compile in a clean directory, or delete the `.o` files first, so that no object file from a previous compiler is reused.
