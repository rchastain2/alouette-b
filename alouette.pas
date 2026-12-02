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
      FTime: cardinal;
      FRandom: boolean;
      FDepth: integer;
      FInfinite: boolean;
    protected
      procedure Execute; override;
    public
      constructor Create(const APos: TPosition; const AFrc: boolean; const ATime: cardinal; const ARandom: boolean; const ADepth: integer; const AInfinite: boolean);
  end;

var
  LPos: TPosition;
  LFrc: boolean;
  LMoveStr: string;
  LTimeAv: cardinal;
  LRandMove: boolean;

constructor TSearchThread.Create(const APos: TPosition; const AFrc: boolean; const ATime: cardinal; const ARandom: boolean; const ADepth: integer; const AInfinite: boolean);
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
  LMove := '';
  LMove := GetBestMove(FPos, FFrc, FTime, LMove, FRandom, FDepth);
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
  LInfoProc := @SendInfo;
  LFrc := FALSE;
  LRandMove := (ParamCount() = 1) and ((ParamStr(1) = '-r') or (ParamStr(1) = '--random'));
  NewGame();

  while ReadLn(LCmd) do
  begin
    if LCmd = 'quit' then
      Break
    else if LCmd = 'uci' then
    begin
      Send(Format('id name %s %s', [CAppName, CAppVersion]));
      Send(Format('id author %s', [CAppAuthor]));
      Send(Format('option name UCI_Chess960 type check default %s', [CBoolStr[LFrc]]));
      Send('uciok');
    end
    else if LCmd = 'isready' then
      Send('readyok')
    else if LCmd = 'ucinewgame' then
      NewGame()
    else if BeginsWith('position ', LCmd) then
    begin
      EndSearch();
      if not WordPresent('startpos', LCmd) and WordPresent('fen', LCmd) and not IsValidFen(GetFen(LCmd)) then
        Continue;
      ClearHistory();
      if WordPresent('startpos', LCmd) then
      begin
        LPos := EncodePosition();
        AppendToHistory(LPos);
      end
      else if WordPresent('fen', LCmd) then
      begin
        LFen := GetFen(LCmd);
        LPos := EncodePosition(LFen, LFrc);
        AppendToHistory(LPos);
      end;
      if WordPresent('moves', LCmd) then
        for LIdx := 4 to WordsNumber(LCmd) do
        begin
          LMoveStr := GetWord(LIdx, LCmd);
          if IsChessMove(LMoveStr) then
          begin
            if not Move.DoMove(LPos, LMoveStr) then
              Break;
            AppendToHistory(LPos);
          end;
        end;
    end
    else if BeginsWith('go', LCmd) then
    begin
      EndSearch();
      LInfinite := WordPresent('infinite', LCmd);
      if not GetGoParam('depth', LCmd, LGoDepth) then
        LGoDepth := 0;
      if LInfinite then
        LTimeAv := High(integer)
      else if GetGoParam('movetime', LCmd, LMTime) then
        LTimeAv := Max(1, LMTime - CTimeMargin)
      else if GetGoParam(CTimeName[LPos.Side], LCmd, LSideTime) then
      begin
        if not GetGoParam(CIncName[LPos.Side], LCmd, LSideInc) then
          LSideInc := 0;
        if not (GetGoParam('movestogo', LCmd, LMTG) and (LMTG > 0)) then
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
    else if LCmd = 'stop' then
      LStop := TRUE
    else if BeginsWith('setoption name UCI_Chess960 value ', LCmd) then
      LFrc := WordPresent('true', LCmd)
    else if LCmd = 'board' then
      Send(PosToText(LPos))
    else if LCmd = 'moves' then
      DisplayLegalMoves(LPos)
    else if IsPerftCmd(LCmd, LDepth) then
      Start(LPos, LDepth)
    else if LCmd = 'help' then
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
end.
