program BestDemo;

uses
  ClassicPascalTypes, SysUtils, Chess, History, Best;

const
  CPositions: array[0..6] of string = (
    'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1',
    '6k1/5ppp/8/8/8/8/5PPP/3R2K1 w - - 0 1',
    'r1bqkb1r/pppp1ppp/2n2n2/4p2Q/2B1P3/8/PPPP1PPP/RNB1K1NR w KQkq - 4 4',
    '3rk3/8/8/8/8/8/5PPP/6K1 b - - 0 1',
    '4k3/8/8/3q4/8/8/3R4/4K3 w - - 0 1',
    '7k/5Q2/6K1/8/8/8/8/8 b - - 0 1',
    'r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1'
  );
  CDepth = 3;

procedure ShowInfo(const AText: string);
begin
  WriteLn(AText);
end;

var
  LPos: TPosition;
  LMove: string;
  i: integer;

begin
  LInfoProc := @ShowInfo;
  for i := 0 to High(CPositions) do
  begin
    WriteLn(CPositions[i]);
    LPos := EncodePosition(CPositions[i]);
    ClearHistory();
    AppendToHistory(LPos);
    LMove := '';
    GetBestMove(LPos, FALSE, 60000, LMove, FALSE, CDepth);
    WriteLn('bestmove ', LMove);
  end;
end.
