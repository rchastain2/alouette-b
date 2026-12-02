program PSTDemo;

uses
  ClassicPascalTypes, SysUtils, PST;

procedure PrintTable(const AName: string; const ATable: TPST);
var
  x, y: integer;
  s: string;
begin
  WriteLn(AName);
  for y := 7 downto 0 do
  begin
    s := '';
    for x := 0 to 7 do
      s := s + Format('%3d', [ATable[8 * y + x]]);
    WriteLn(s);
  end;
end;

begin
  PrintTable('PST_WP', PST_WP);
  PrintTable('PST_BP', PST_BP);
  PrintTable('PST_WN', PST_WN);
  PrintTable('PST_BN', PST_BN);
  PrintTable('PST_WB', PST_WB);
  PrintTable('PST_BB', PST_BB);
  PrintTable('PST_WR', PST_WR);
  PrintTable('PST_BR', PST_BR);
  PrintTable('PST_WQ', PST_WQ);
  PrintTable('PST_BQ', PST_BQ);
  PrintTable('PST_WK', PST_WK);
  PrintTable('PST_BK', PST_BK);
end.
