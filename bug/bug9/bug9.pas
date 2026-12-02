{
  Blaise performance issue: a const record parameter is copied on entry,
  local arrays are cleared on each call, and the static runtime copies and
  clears memory one byte at a time.

  Compiler: Blaise v0.16.1, linux-x86_64 (also with the development branch, commit 996868f6).
  Status: open (still present in Blaise 0.16.1).

  ReadConst only reads one field of a 104-byte record passed as const, yet
  the generated code starts with a call to memcpy that copies the whole
  record into the stack frame. FPC and Delphi pass such a parameter by
  reference. ReadVar, with a var parameter, does not copy anything.

  UseLocal declares a local array that is never read before being written;
  each call clears it with memset.

  In the default static, libc-free binary, memcpy and memset come from
  runtime.cstub.pas, where they are byte loops (about 20 instructions per
  byte). With --dynamic, the C library versions are used and the copies are
  much cheaper, but they are still made.

  In the Alouette chess engine, these copies take 45% of the instructions
  executed by perft (callgrind), and --dynamic makes perft 40% faster.

  Build and run:
    blaise --source bug9.pas --output bug9
    ./bug9
    blaise --source bug9.pas --output bug9 --dynamic
    ./bug9

  Expected output: the const and var calls take about the same time, and the
  local array costs nothing.

  Actual output (times vary from one machine to another; the last line is
  the same in all cases):

    static binary              --dynamic
    const record: 4435 ms      const record: 126 ms
    var record:     63 ms      var record:    62 ms
    local array: 26272 ms      local array:  345 ms

  The disassembly of ReadConst shows the copy:
    mov    $0x68,%rdx
    call   memcpy
}

program Bug9;

uses
  ClassicPascalTypes, DateUtils;

type
  TBig = record
    A: array[0..12] of Int64;
  end;

function ReadConst(const R: TBig): Int64;
begin
  result := R.A[0];
end;

function ReadVar(var R: TBig): Int64;
begin
  result := R.A[0];
end;

function UseLocal(const N: Int64): Int64;
var
  L: array[0..255] of Int32;
begin
  L[0] := N;
  result := L[0];
end;

const
  CCount = 10000000;

var
  R: TBig;
  i: integer;
  s, t: Int64;

begin
  R.A[0] := 1;
  s := 0;

  t := InstantNow().ToUnixMillis();
  for i := 1 to CCount do
    s := s + ReadConst(R);
  WriteLn('const record: ', InstantNow().ToUnixMillis() - t, ' ms');

  t := InstantNow().ToUnixMillis();
  for i := 1 to CCount do
    s := s + ReadVar(R);
  WriteLn('var record:   ', InstantNow().ToUnixMillis() - t, ' ms');

  t := InstantNow().ToUnixMillis();
  for i := 1 to CCount do
    s := s + UseLocal(i);
  WriteLn('local array:  ', InstantNow().ToUnixMillis() - t, ' ms');

  WriteLn(s);
end.
