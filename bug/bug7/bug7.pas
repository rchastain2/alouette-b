{
  Blaise compiler bug: typed array constant of a named type rejected when its first element is an expression.

  Compiler: Blaise v0.16.1, linux-x86_64 (also with the development branch, commit 996868f6).
  Status: open (still present in Blaise 0.16.1).

  A typed constant is declared with a named array type. If the first element
  of the constant is not a plain literal (a negative number such as -1, or an
  expression such as 1+1 or Ord(1)), the declaration is rejected. The same
  declaration works:
  - if the array type is written in the declaration of the constant instead
    of being named;
  - if the first element is put between parentheses, as in ((-1), 2);
  - for the elements after the first one.

  Build and run:
    blaise --source bug7.pas --output bug7
    ./bug7

  Expected output:
    -1 2

  Actual output (compilation fails):
    Parse error: Expected ')' but got ',' at line 41 col 21 in bug7.pas
}

program Bug7;

uses
  ClassicPascalTypes;

type
  TArr = array[0..1] of integer;

const
{ Accepted: the type is not named. }
  CInline: array[0..1] of integer = (-1, 2);
{ Accepted: the first element is between parentheses. }
  CParen: TArr = ((-1), 2);
{ Rejected: the first element is a negative number. }
  CNamed: TArr = (-1, 2);

begin
  WriteLn(CNamed[0], ' ', CNamed[1]);
end.
