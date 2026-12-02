{**
  @abstract(Fonctions pour l'analyse des commandes.)
  Fonctions pour l'analyse des commandes.
}

unit Utils;

interface

uses
  ClassicPascalTypes, Classes;

procedure SplitCommand(const ACmd: string; ATokens: TStringList);
function GetFen(ATokens: TStringList): string;
function GetIntParam(ATokens: TStringList; const AName: string; out AValue: integer): boolean;
function TryStrToInt(const AStr: string; out AValue: integer): boolean;

implementation

uses
  SysUtils, StrUtils;

procedure SplitCommand(const ACmd: string; ATokens: TStringList);
var
  LParts: TStringList;
  LIdx: integer;
  LToken: string;
begin
  ATokens.Clear();
  LParts := TStringList.Create();
  try
    SplitIntoList(ReplaceAll(ACmd, Chr(9), Chr(32)), 32, LParts);
    for LIdx := 0 to LParts.Count - 1 do
    begin
      LToken := Trim(LParts[LIdx]);
      if LToken <> '' then
        ATokens.Add(LToken);
    end;
  finally
    LParts.Free();
  end;
end;

function GetFen(ATokens: TStringList): string;
var
  LIdx, LFirst, LLast: integer;
begin
  result := '';
  LFirst := ATokens.IndexOf('fen') + 1;
  if LFirst = 0 then
    Exit;
  LLast := ATokens.IndexOf('moves') - 1;
  if LLast < LFirst then
    LLast := ATokens.Count - 1;
  for LIdx := LFirst to LLast do
    if LIdx = LFirst then
      result := ATokens[LIdx]
    else
      result := result + ' ' + ATokens[LIdx];
end;

function GetIntParam(ATokens: TStringList; const AName: string; out AValue: integer): boolean;
var
  LIdx: integer;
begin
  AValue := 0;
  LIdx := ATokens.IndexOf(AName);
  result := (LIdx >= 0) and (LIdx < ATokens.Count - 1) and TryStrToInt(ATokens[LIdx + 1], AValue);
end;

function TryStrToInt(const AStr: string; out AValue: integer): boolean;
begin
  AValue := StrToIntDef(AStr, 0);
  result := StrToIntDef(AStr, 0) = StrToIntDef(AStr, 1);
end;

end.
