{
  Blaise compiler bug: overloaded nested procedures produce a duplicate assembler label.

  Compiler: Blaise v0.16.1, linux-x86_64 (also with the development branch, commit 996868f6).
  Status: open (still present in Blaise 0.16.1).

  Two procedures nested in the same procedure have the same name and are
  declared with the overload directive. Both are given the same assembler
  label, and compilation fails. The same overloaded procedures work when
  they are not nested.

  Build and run:
    blaise --source bug8.pas --output bug8
    ./bug8

  Expected output:
    1
    a

  Actual output (compilation fails):
    Internal assembler error: line 26: duplicate label: Outer_Show
}

program Bug8;

uses
  ClassicPascalTypes;

procedure Outer;

  procedure Show(const A: integer); overload;
  begin
    WriteLn(A);
  end;

  procedure Show(const A: string); overload;
  begin
    WriteLn(A);
  end;

begin
  Show(1);
  Show('a');
end;

begin
  Outer();
end.
