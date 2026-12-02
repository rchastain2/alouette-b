program HistoryDemo;

uses
  ClassicPascalTypes, Chess, Move, History;

const
  CMoves: array[0..3] of string = ('g1f3', 'g8f6', 'f3g1', 'f6g8');

var
  LPos: TPosition;
  i: integer;

begin
  LPos := EncodePosition();
  ClearHistory();
  AppendToHistory(LPos);
  for i := 0 to 3 do
  begin
    DoMove(LPos, CMoves[i]);
    WriteLn(CMoves[i], ' ', FindInHistory(LPos));
    AppendToHistory(LPos);
  end;
  ClearHistory();
  WriteLn(FindInHistory(LPos));
end.
