{**
  @abstract(Programme principal du moteur d'échecs.)
  Interface du moteur d'échecs.
}

program Alouette;

uses
  ClassicPascalTypes, Classes, SysUtils, Math,
  Chess, Move, Best, Utils, Perft, History;

const
  CAppName    = 'Alouette-B';
  CAppVersion = '261202';
  CAppAuthor  = 'Roland Chastain';

var
  LLock: TCriticalSection;

procedure Send(const AMessage: string);
begin
  LLock.Enter();
  try
    WriteLn(AMessage);
  finally
    LLock.Leave();
  end;
end;

procedure SendInfo(const AText: string);
begin
  Send(AText);
end;

type
  {** Fil d'exécution pour la recherche du meilleur coup. }
  TSearchThread = class(TThread)
    private
      FPos: TPosition;
      FFrc: boolean;
      FTime: integer;
      FRandom: boolean;
      FDepth: integer;
      FInfinite: boolean;
    protected
      procedure Execute; override;
    public
      constructor Create(const APos: TPosition; const AFrc: boolean; const ATime: integer; const ARandom: boolean; const ADepth: integer; const AInfinite: boolean);
  end;

var
  LPos: TPosition;
  LFrc: boolean;
  LTimeAv: integer;
  LRandMove: boolean;

constructor TSearchThread.Create(const APos: TPosition; const AFrc: boolean; const ATime: integer; const ARandom: boolean; const ADepth: integer; const AInfinite: boolean);
begin
  inherited Create(TRUE);
  FPos := APos;
  FFrc := AFrc;
  FTime := ATime;
  FRandom := ARandom;
  FDepth := ADepth;
  FInfinite := AInfinite;
end;

procedure TSearchThread.Execute;
var
  LMove: string;
begin
  LMove := GetBestMove(FPos, FFrc, FTime, FRandom, FDepth);
  while FInfinite and not LStop do
    Sleep(10);
  Send(Format('bestmove %s', [LMove]));
end;

const
  CBoolStr: array[boolean] of string = ('false', 'true');
  CTimeMargin = 50;
  CTimeName: array[boolean] of string = ('wtime', 'btime');
  CIncName: array[boolean] of string = ('winc', 'binc');

var
  LCmd: string;
  LIdx: integer;
  LMTime, LSideTime, LSideInc, LMTG, LGoDepth: integer;
  LInfinite: boolean;
  LThread: TSearchThread;
  LDepth: integer;
  LFen: string;
  LTokens: TStringList;
  LName: string;
  LFirst: integer;

procedure EndSearch();
begin
  if Assigned(LThread) then
  begin
    LStop := TRUE;
    LThread.WaitFor();
    LThread := nil;
  end;
end;

procedure NewGame();
begin
  EndSearch();
  ClearHistory();
  LPos := EncodePosition();
  AppendToHistory(LPos);
end;

begin
  LThread := nil;
  LLock := TCriticalSection.Create();
  LTokens := TStringList.Create();
  LInfoProc := @SendInfo;
  LFrc := FALSE;
  LRandMove := (ParamCount() = 1) and ((ParamStr(1) = '-r') or (ParamStr(1) = '--random'));
  NewGame();

  while ReadLn(LCmd) do
  begin
    SplitCommand(LCmd, LTokens);
    if LTokens.Count = 0 then
      Continue;
    LName := LTokens[0];
    if LName = 'quit' then
      Break
    else if LName = 'uci' then
    begin
      Send(Format('id name %s %s', [CAppName, CAppVersion]));
      Send(Format('id author %s', [CAppAuthor]));
      Send(Format('option name UCI_Chess960 type check default %s', [CBoolStr[LFrc]]));
      Send('uciok');
    end
    else if LName = 'isready' then
      Send('readyok')
    else if LName = 'ucinewgame' then
      NewGame()
    else if LName = 'position' then
    begin
      EndSearch();
      if LTokens.IndexOf('startpos') = 1 then
        LPos := EncodePosition()
      else if LTokens.IndexOf('fen') = 1 then
      begin
        LFen := GetFen(LTokens);
        if not IsValidFen(LFen) then
          Continue;
        LPos := EncodePosition(LFen, LFrc);
      end
      else
        Continue;
      ClearHistory();
      AppendToHistory(LPos);
      LFirst := LTokens.IndexOf('moves') + 1;
      if LFirst > 0 then
        for LIdx := LFirst to LTokens.Count - 1 do
        begin
          if not Move.DoMove(LPos, LTokens[LIdx]) then
            Break;
          AppendToHistory(LPos);
        end;
    end
    else if LName = 'go' then
    begin
      EndSearch();
      LInfinite := LTokens.IndexOf('infinite') > 0;
      if not GetIntParam(LTokens, 'depth', LGoDepth) then
        LGoDepth := 0;
      if LInfinite then
        LTimeAv := High(integer)
      else if GetIntParam(LTokens, 'movetime', LMTime) then
        LTimeAv := Max(1, LMTime - CTimeMargin)
      else if GetIntParam(LTokens, CTimeName[LPos.Side], LSideTime) then
      begin
        if not GetIntParam(LTokens, CIncName[LPos.Side], LSideInc) then
          LSideInc := 0;
        if not (GetIntParam(LTokens, 'movestogo', LMTG) and (LMTG > 0)) then
          LMTG := 49;
        LTimeAv := Max(1, Min(LSideTime - CTimeMargin, (LSideTime - CTimeMargin) div (LMTG + 1) + LSideInc));
      end
      else if LGoDepth > 0 then
        LTimeAv := High(integer)
      else
        LTimeAv := 1000;

      LStop := FALSE;
      LThread := TSearchThread.Create(LPos, LFrc, LTimeAv, LRandMove, LGoDepth, LInfinite);
      LThread.Start();
    end
    else if LName = 'stop' then
      LStop := TRUE
    else if (LName = 'setoption') and (LTokens.Count = 5) and (LTokens[1] = 'name') and (LTokens[2] = 'UCI_Chess960') and (LTokens[3] = 'value') then
      LFrc := LTokens[4] = 'true'
    else if LName = 'board' then
      Send(PosToText(LPos))
    else if LName = 'moves' then
    begin
      LLock.Enter();
      try
        DisplayLegalMoves(LPos);
      finally
        LLock.Leave();
      end;
    end
    else if (LName = 'perft') and (LTokens.Count > 1) and TryStrToInt(LTokens[1], LDepth) then
    begin
      LLock.Enter();
      try
        Start(LPos, LDepth);
      finally
        LLock.Leave();
      end;
    end
    else if LName = 'help' then
      Send(
        'UCI commands:' + LineEnding +
        '  go depth <x>' + LineEnding +
        '  go infinite' + LineEnding +
        '  go movetime <x>' + LineEnding +
        '  go wtime <x> btime <x> [winc <x> binc <x>] [movestogo <x>]' + LineEnding +
        '  isready' + LineEnding +
        '  position fen <fen> [moves ...]' + LineEnding +
        '  position startpos [moves ...]' + LineEnding +
        '  quit' + LineEnding +
        '  setoption name UCI_Chess960 value <true,false>' + LineEnding +
        '  stop' + LineEnding +
        '  uci' + LineEnding +
        '  ucinewgame' + LineEnding +
        'Custom commands:' + LineEnding +
        '  board (display the current board)' + LineEnding +
        '  help' + LineEnding +
        '  moves (display legal moves for the current position)' + LineEnding +
        '  perft <x>'
      );
  end;
  EndSearch();
  LTokens.Free();
end.
