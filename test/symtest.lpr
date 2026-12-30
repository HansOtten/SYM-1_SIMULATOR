program symtest;
{$mode objfpc}{$H+}
uses cthreads, Interfaces, SysUtils, Forms, LazSerialPort, umainsym1sim, u6502cpu, uconsole, udebugwindow, usym1, ucassette,
 ufileload, ufilesave, usymboltable, uwatchbreak, uprofiler, usettings;
{$R *.res}
var cap: file of byte; pass,fail:integer;
function Run(const s:string; maxc:int64; const stopat:string=''):string;
var i:integer; st,p0:int64; b:byte; r:string;
begin
  p0:=FileSize(SaveTextFile); i:=1; st:=CycleCount;
  repeat
    if ResetKeyPressed then begin ResetKeyPressed:=false; PressRST end;
    if (i<=length(s)) and not KeyAvailable and Idle then begin lastKey:=s[i]; KeyAvailable:=true; inc(i) end;
    Onestep;
    if Idle and (i>length(s)) and not KeyAvailable then break;
  until CycleCount-st>maxc;
  r:=''; Seek(SaveTextFile,p0);
  while not eof(SaveTextFile) do begin read(SaveTextFile,b); if b=13 then r:=r+'|' else if b>=32 then r:=r+chr(b) end;
  Run:=r;
end;
procedure Chk(const n:string; ok:boolean; const x:string);
begin if ok then inc(pass) else inc(fail); writeln(BoolToStr(ok,'ok   ','FAIL '),n,'  ',x) end;
function Has(const s,t:string):boolean; begin Has:=pos(t,s)>0 end;
var r:string; i:integer; c0:int64; dur:string;
function Pat(j:integer):byte;
{ SUPERMON 1.0 can not load the byte 2F in KIM format, see the README }
begin Pat:=(j*7+3) and $FF; if (MonitorVersion=10) and (Pat=$2F) then Pat:=$2E end;
procedure Tape(const n,sv,ld:string);
var j:integer; bad:integer; c1:int64;
begin
  for j:=0 to 511 do memory[$0400+j]:=Pat(j);
  Cassette.NewTape; r:=Run(sv,2000000000); c1:=Cassette.LengthSeconds;
  Chk(n+' save',not Has(r,'ER'),r+' tape '+IntToStr(c1)+' s');
  for j:=0 to 511 do memory[$0400+j]:=0;
  Cassette.Rewind; r:=Run(ld,2000000000); bad:=0;
  for j:=0 to 511 do if memory[$0400+j]<>Pat(j) then inc(bad);
  Chk(n+' load',(bad=0) and not Has(r,'ER'),r+' bad '+IntToStr(bad));
  Cassette.SaveWav('t.wav'); for j:=0 to 511 do memory[$0400+j]:=0;
  Cassette.LoadWav('t.wav'); r:=Run(ld,2000000000); bad:=0;
  for j:=0 to 511 do if memory[$0400+j]<>Pat(j) then inc(bad);
  Chk(n+' via WAV',(bad=0) and not Has(r,'ER'),r+' bad '+IntToStr(bad));
end;
procedure Poke(a:integer; const h:string); var j:integer;
begin for j:=0 to length(h) div 2-1 do memory[a+j]:=StrToInt('$'+copy(h,j*2+1,2)) end;
begin
  Application.Initialize;
  Application.CreateForm(TfSYM1SIM, fSYM1SIM); Application.CreateForm(TFconsole, Fconsole);
  Application.CreateForm(TFdebugwindow, Fdebugwindow);
  Application.CreateForm(TFwatchBreak, FwatchBreak); Application.CreateForm(TFprofiler, Fprofiler);
  Reset_VT; AssignFile(SaveTextFile,'cap.txt'); Rewrite(SaveTextFile); SaveTextOpen:=true;
  { parameter 10 or 11: version of the monitor }
  MonitorVersion:=StrToIntDef(ParamStr(1),11); LoadMonitorROM; PressRST; writeln('SUPERMON ',MonitorVersion);
  TTY_on:=true;
  r:=Run('',5000000); Chk('log on',Has(r,'.'),r);
  r:=Run('D200'#13'A94120478A60'#13,5000000); Chk('deposit',memory[$200]=$A9,r);
  r:=Run('V200-20F'#13,5000000); Chk('verify',Has(r,'A9 41 20 47 8A 60'),r);
  r:=Run('G200'#13,5000000); Chk('go',Has(r,'A'),r);
  r:=Run('F55,300-30F'#13'V300'#13,5000000); Chk('fill',memory[$30F]=$55,r);
  r:=Run('B400,200-20F'#13,5000000); Chk('block move',memory[$400]=$A9,r);
  r:=Run('Z'#13,5000000); Chk('error',Has(r,'ER'),r);
  Tape('KIM format','S11,400-5FF'#13,'L11'#13); Tape('high speed','S22,400-5FF'#13,'L22'#13);
  { data with 2F in KIM format: good in 1.1, checksum error CC in 1.0 }
  Poke($400,'010203042F05060708'); Cassette.NewTape; Run('S11,400-408'#13,2000000000); Poke($400,'000000000000000000');
  Cassette.Rewind; r:=Run('L11'#13,2000000000);
  if MonitorVersion=10 then Chk('2F ends KIM tape in 1.0',Has(r,'ER CC') and (memory[$405]=0),r)
  else Chk('2F in KIM tape',(memory[$404]=$2F) and (memory[$408]=8) and not Has(r,'ER'),r);
  { BRK, IRQ from VIA T1 , NMI trace }
  Poke($200,'A200E8E800EA'); r:=Run('G200'#13,5000000); Chk('BRK',Has(r,'0204,0')or Has(r,'0205,0'),r);
  r:=Run('R'#13#13,5000000); Chk('registers',Has(r,'P'),r);
  { VIA1 T1 free run irq: count in $10; UIRQVC A678 }
  Poke($220,'A9408D0BA0A9C08D0EA0A9E68D04A0A9038D05A058A510C90AD0FA788D0EA060'); { stops at 10 }
  Poke($260,'E61048AD04A06840'); memory[$10]:=0;
  r:=Run('W0'#13,3000000);
  memory[$A678]:=$60; memory[$A679]:=$02; memory[$FFF8]:=$60; memory[$FFF9]:=$02; c0:=CycleCount;
  r:=Run('G220'#13,5000000); Chk('VIA T1 interrupts',(memory[$10]=10)and(CycleCount-c0>10000),r+' cycles '+IntToStr(CycleCount-c0));
  VIA1.Reset;
  { trace: TV=1.. debug on }
  Poke($200,'A900A901A902A903A90400'); r:=Run('W0'#13,300000); memory[$A656]:=1; memory[$FFD6]:=1;
  DebugOn:=true; r:=Run('G200'#13,60000000); Chk('trace with debug on',Has(r,'0202,00') and Has(r,'0204,01'),r); DebugOn:=false;
  PressRST; r:=Run('',5000000);
  r:=Run('J0'#13,50000000); Chk('BASIC start',Has(r,'MEMORY SIZE?'),r);
  r:=Run(#13#13,500000000); Chk('BASIC sign on',Has(r,'BASIC V1.1')and Has(r,'BYTES FREE'),r);
  r:=Run('10 FOR I=1 TO 5'#13'20 PRINT I;I*I;SQR(I)'#13'30 NEXT'#13'RUN'#13,500000000); Chk('BASIC run',Has(r,'5  25  2.23606798'),r);
  Cassette.NewTape; r:=Run('SAVE A'#13,2000000000); Cassette.Rewind; r:=r+Run('NEW'#13'LOAD A'#13'LIST'#13,2000000000);
  Chk('BASIC save/load',Has(r,'LOADED') and Has(r,'20 PRINT I;I*I;SQR(I)'),r);
  PressRST; r:=Run('',5000000); r:=Run('GB000'#13,50000000); Chk('RAE start',Has(r,'RAE'),r);
  r:=Run('10 .BA $300'#13'20 .OS'#13'30LOOP LDA #$41'#13'40 JSR $8A47'#13'50 RTS'#13'60 .EN'#13'PR'#13'AS'#13,900000000); Chk('RAE assemble',(memory[$300]=$A9)and(memory[$302]=$20),r);
  writeln(pass,' passed ',fail,' failed'); CloseFile(SaveTextFile); Halt(fail);
end.
