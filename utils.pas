{**
  @abstract(Fonctions pour l'analyse des commandes.)
  Fonctions pour l'analyse des commandes.
}

unit Utils;

interface

uses
  ClassicPascalTypes;

function BeginsWith(const ASubStr, AStr: string): boolean;
function WordsNumber(const AStr: string): integer;
function WordPresent(const AWord, AStr: string): boolean;
function GetWord(const AIndex: integer; const AStr: string): string;
function GetFen(const AStr: string): string;
function IsChessMove(const AStr: string): boolean;
function GetGoParam(const AName, AStr: string; out AValue: integer): boolean;
function IsPerftCmd(const AStr: string; out ADepth: integer): boolean;

implementation

uses
  SysUtils;

const
  CSpace = 32;

function TryStrToInt(const AStr: string; out AValue: integer): boolean;
begin
  AValue := StrToIntDef(AStr, 0);
  result := StrToIntDef(AStr, 0) = StrToIntDef(AStr, 1);
end;

function BeginsWith(const ASubStr, AStr: string): boolean;
begin
  result := Pos(ASubStr, AStr) = 0;
end;

function WordsNumber(const AStr: string): integer;
var
  i: integer;
begin
  result := 0;
  i := 0;
  while i < Length(AStr) do
  begin
    while (i < Length(AStr)) and (OrdAt(AStr, i) = CSpace) do
      Inc(i);
    if i < Length(AStr) then
      Inc(result);
    while (i < Length(AStr)) and (OrdAt(AStr, i) <> CSpace) do
      Inc(i);
  end;
end;

function WordPresent(const AWord, AStr: string): boolean;
var
  i: integer;
begin
  for i := 1 to WordsNumber(AStr) do
    if GetWord(i, AStr) = AWord then
      Exit(TRUE);
  result := FALSE;
end;

function GetWord(const AIndex: integer; const AStr: string): string;
var
  i, n, LStart: integer;
begin
  result := '';
  n := 0;
  i := 0;
  while i < Length(AStr) do
  begin
    while (i < Length(AStr)) and (OrdAt(AStr, i) = CSpace) do
      Inc(i);
    if i >= Length(AStr) then
      Break;
    LStart := i;
    while (i < Length(AStr)) and (OrdAt(AStr, i) <> CSpace) do
      Inc(i);
    Inc(n);
    if n = AIndex then
      Exit(Copy(AStr, LStart, i - LStart));
  end;
end;

function GetFen(const AStr: string): string;
begin
  result := Format('%s %s %s %s %s %s', [
    GetWord(3, AStr),
    GetWord(4, AStr),
    GetWord(5, AStr),
    GetWord(6, AStr),
    GetWord(7, AStr),
    GetWord(8, AStr)
  ]);
end;

function IsChessMove(const AStr: string): boolean;
begin
  result := (Length(AStr) >= 4)
    and (OrdAt(AStr, 0) >= Ord('a')) and (OrdAt(AStr, 0) <= Ord('h'))
    and (OrdAt(AStr, 1) >= Ord('1')) and (OrdAt(AStr, 1) <= Ord('8'))
    and (OrdAt(AStr, 2) >= Ord('a')) and (OrdAt(AStr, 2) <= Ord('h'))
    and (OrdAt(AStr, 3) >= Ord('1')) and (OrdAt(AStr, 3) <= Ord('8'));
end;

function GetGoParam(const AName, AStr: string; out AValue: integer): boolean;
var
  i: integer;
begin
  AValue := 0;
  result := FALSE;
  for i := 2 to Pred(WordsNumber(AStr)) do
    if GetWord(i, AStr) = AName then
      Exit(TryStrToInt(GetWord(Succ(i), AStr), AValue));
end;

function IsPerftCmd(const AStr: string; out ADepth: integer): boolean;
var
  i: integer;
begin
  ADepth := 0;
  result := WordPresent('perft', AStr) and TryStrToInt(GetWord(2, AStr), i);
  if result then
    ADepth := i;
end;

end.
