unit usym1;

{
  Last update Hans Otten, December 2026

  MIT License

  Copyright (c) 2026 Hans Otten

  Permission is hereby granted, free of charge, to any person obtaining a copy
  of this software and associated documentation files (the "Software"), to deal
  in the Software without restriction, including without limitation the rights
  to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
  copies of the Software, and to permit persons to whom the Software is
  furnished to do so, subject to the following conditions:

  The above copyright notice and this permission notice shall be included in all
  copies or substantial portions of the Software.

  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
  AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
  LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
  OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
  SOFTWARE.
  }

{ break and watch added }


{ The SYM-1: memory, 6532, three 6522's, keypad, display and cassette

  0000 - 7FFF RAM
  8000 - 8FFF SUPERMON 1.1 or 1.0
  9000 - 9FFF RAM
  A000 - A3FF 6522 #1 (U25) application connector, cassette in, motor
  A400 - A5FF 6532    (U27) keypad, display, terminal, cassette out, timer
  A600 - A7FF 6532    system RAM, 128 bytes
  A800 - ABFF 6522 #2 (U28) auxiliary application connector
  AC00 - AFFF 6522 #3 (U29) write protect and debug on/off
  B000 - BFFF RAE-1 first half, or RAM
  C000 - DFFF BASIC, or RAM
  E000 - EFFF RAE-1 second half, or RAM
  F000 - FF7F RAM
  FF80 - FFFF echo of the system RAM, so the vectors are in RAM.
              After a hardware reset the end of the monitor ROM is found
              here, until the monitor writes to the PCR of 6522 #1

  Keypad, display and cassette are emulated on the level of the chips.
  Nothing is patched in the monitor ROM.
  Only the bit banged terminal I/O is taken over by the console, at the
  entry points INTCHR, TOUT, TSTAT and BAUD of the monitor, when the TTY
  switch is on.

  6532

  PA0 - PA6 display segments a - g / keypad columns
  PA7       decimal point          / keypad row 0
  PB0 - PB2 digit select           / keypad rows 1 - 3
  PB0 - PB3 to decoder: 0 - 5 digits, 6 beeper, 7 cassette out
  PB4 CRT out, PB5 TTY out, PB6 TTY in, PB7 CRT in
}

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, uvia6522, uriot6532, ucassette ;

const
  aVIA1   = $A000 ;
  aRIOT   = $A400 ;
  aSYSRAM = $A600 ;
  aVIA2   = $A800 ;
  aVIA3   = $AC00 ;

  { monitor entry points, the same in SUPERMON 1.0 and 1.1 }
  INTCHR = $8A58 ; { terminal character in }
  TOUT   = $8AA0 ; { terminal character out }
  TSTAT  = $8B3C ; { terminal status }
  BAUD   = $8AFF ; { determine baud rate }
  SWLP   = $8B6C ; { after reset: wait for keypad or terminal }
  LOGON  = $8B76 ; { log on to terminal }
  SDBYT  = $A651 ; { baud rate }
  TECHO  = $A653 ; { bit 7: echo }

  { keypad: matrix row * 8 + column }
  SYMkeyCR     = $04 ;
  SYMkeyGO     = $05 ;
  SYMkeyLD2    = $06 ;
  SYMkeyMINUS  = $0C ;
  SYMkeyREG    = $0D ;
  SYMkeySAV2   = $0E ;
  SYMkeyARROW  = $14 ;
  SYMkeyMEM    = $15 ;
  SYMkeySHIFT  = $1C ;
  { not in the matrix }
  SYMkeyRST      = $20 ;
  SYMkeyDEBUGON  = $21 ;
  SYMkeyDEBUGOFF = $22 ;
  SYMnokey       = -1 ;

  SYMkeyHex : array[0..15] of integer =
    ($00, $08, $10, $18, $01, $09, $11, $19,
     $02, $0A, $12, $1A, $03, $0B, $13, $1B) ;

var
  memory    : array[0.. $FFFF] of byte ;
  VIA1,
  VIA2,
  VIA3      : TVIA6522 ;
  RIOT      : TRIOT6532 ;
  Cassette  : TCassette ;

  CycleCount  : int64 ;    { cycles since start }
  PowerOnReset,            { ROM at FF80, until the monitor switches it off }
  DebugOn     : boolean ;  { debug flip-flop }
  MouseOnKey  : boolean ;  { key stays down as long as the mouse button }
  Idle        : boolean ;  { monitor waits for a character of the console }
  BasicInstalled,
  RaeInstalled : boolean ;
  MonitorVersion : integer ; { 10 or 11 }

  { segments of the six digits, all segments lit since last ReadDisplay }
  Digits    : array[0..5] of byte ;

{ for CPU emulation }
function ReadMem(address : word) : byte ;
procedure writeMem(address : word ; data: byte) ;
procedure Onestep ;
procedure OutChar(kar : char) ;

{ clear memory, load ROMs, power on reset }
procedure ResetSYM ;
{ SUPERMON 1.0 or 1.1, according to MonitorVersion }
procedure LoadMonitorROM ;
{ RST key }
procedure PressRST ;

procedure PressKey(key : integer) ;
function  ActiveKey : integer ;
procedure ReadDisplay ;

implementation

uses
  u6502cpu, uconsole, umainsym1sim, udebugwindow, uprofiler, usettings ;

const
  {$I symmon10.inc }
  {$I symmon11.inc }
  {$I basicrom.inc }
  {$I raerom1.inc }
  {$I raerom2.inc }

  MaxKeys    = 256 ;
  KeyDownTime = 60000 ;   { cycles a key is at least down }
  KeyUpTime   = 120000 ;  { cycles between two keys, debounce of monitor }

var
  KeyQueue     : array[0..MaxKeys - 1] of integer ;
  KeyIn,
  KeyOut       : integer ;
  KeyNow       : integer ;
  KeyTime      : int64 ;

procedure OutChar(kar : char) ;

begin
  if SaveTextOpen
    then
      write(SaveTextFile, ord(kar)) ;
  if SerialOut
    then
      fSYM1SIM.SerialPort.WriteData(kar)
    else
      VT_ShowChar(kar) ;
end;

{ ---- keypad ---- }

procedure PressKey(key : integer) ;
begin
  case key of
    SYMkeyRST      : ResetKeyPressed := true ;
    SYMkeyDEBUGON  : DebugOn := true ;
    SYMkeyDEBUGOFF : DebugOn := false ;
    0 .. $1F       :
      if ((KeyIn + 1) mod MaxKeys) <> KeyOut
        then
          begin
            KeyQueue[KeyIn] := key ;
            KeyIn := (KeyIn + 1) mod MaxKeys ;
          end;
  end;
end;

function ActiveKey : integer ;

{ key that is down now }

begin
  if KeyNow <> SYMnokey
    then
      begin
        if (CycleCount - KeyTime > KeyDownTime) and (not MouseOnKey)
          then
            begin
              KeyNow := SYMnokey ;
              KeyTime := CycleCount ;
            end;
      end
  else if (KeyIn <> KeyOut) and (CycleCount - KeyTime > KeyUpTime)
    then
      begin
        KeyNow := KeyQueue[KeyOut] ;
        KeyOut := (KeyOut + 1) mod MaxKeys ;
        KeyTime := CycleCount ;
      end;
  ActiveKey := KeyNow ;
end;

function RIOTInputA : byte ;

{ columns PA0 - PA6 and row 0 at PA7, pulled low by the key that is down }

var
  key, row, column : integer ;
  inp   : byte ;
  rows  : byte ;

begin
  inp := $FF ;
  key := ActiveKey ;
  if key <> SYMnokey
    then
      begin
        row := key shr 3 ;
        column := key and 7 ;
        if row = 0
          then
            begin
              { row 0 is PA7 }
              if ((RIOT.DDRA and $80) <> 0) and ((RIOT.DRA and $80) = 0)
                then
                  inp := inp and (not (1 shl column)) ;
              if ((RIOT.DDRA and (1 shl column)) <> 0) and
                 ((RIOT.DRA  and (1 shl column)) = 0)
                then
                  inp := inp and $7F ;
            end
          else
            begin
              rows := 1 shl (row - 1) ;
              if ((RIOT.DDRB and rows) <> 0) and ((RIOT.DRB and rows) = 0)
                then
                  inp := inp and (not (1 shl column)) ;
            end;
      end;
  RIOTInputA := inp ;
end;

function RIOTInputB : byte ;

{ rows 1 - 3 at PB0 - PB2, no signal from terminal at PB6 and PB7 }

var
  key, row, column : integer ;
  inp : byte ;

begin
  inp := $3F ;
  key := ActiveKey ;
  if key <> SYMnokey
    then
      begin
        row := key shr 3 ;
        column := key and 7 ;
        if (row > 0) and ((RIOT.DDRA and (1 shl column)) <> 0) and
                         ((RIOT.DRA  and (1 shl column)) = 0)
          then
            inp := inp and (not (1 shl (row - 1))) ;
      end;
  RIOTInputB := inp ;
end;

{ ---- display, beeper and cassette out ---- }

procedure Display ;

{ digit selected by PB0 - PB3 shows the segments at PA0 - PA7 }

var
  digit : integer ;

begin
  digit := RIOT.OutB and $0F ;
  if digit <= 5
    then
      Digits[digit] := Digits[digit] or RIOT.OutA
  else if (digit and $07) = 7
    then
      Cassette.WriteLevel((digit and $08) <> 0, CycleCount) ;
end;

procedure ReadDisplay ;

{ start a new period, a digit that is on now stays on }

var
  cnt : integer ;

begin
  for cnt := 0 to 5 do
    Digits[cnt] := 0 ;
  Display ;
end;

{ ---- application connector ---- }

function VIA1InputA : byte ;
begin
  VIA1InputA := GetPAswitches ;
end;

function VIA1InputB : byte ;

{ PB6 is cassette in }

var
  inp : byte ;

begin
  inp := GetPBswitches ;
  if Cassette.Motor
    then
      begin
        if Cassette.ReadLevel(CycleCount)
          then
            inp := inp or $40
          else
            inp := inp and $BF ;
      end;
  VIA1InputB := inp ;
end;

{ ---- memory ---- }

function IsROM(address : word) : boolean ;
begin
  case address shr 12 of
    $8       : IsROM := true ;
    $B, $E   : IsROM := RaeInstalled ;
    $C, $D   : IsROM := BasicInstalled ;
  else
    IsROM := false ;
  end;
end;

procedure CheckWatches(address : word) ;
var
  wcnt : integer ;
begin
  watch_accessed := false ;
  { look up in watch_list }
  wcnt := 1 ;
  while (wcnt < max_watch) and (not watch_accessed) do
    begin
      if (address = watches_list[wcnt])
        then
          begin
            watch_accessed := true ;
            watch_address := address ;
          end ;
      wcnt := wcnt + 1 ;
    end;
end;

function ReadMem(address : word) : byte ;
var
  data : byte ;
begin
  if watches_enabled
    then
      CheckWatches(address) ;
  if ((address and $F000) <> $A000)
    then
      begin
        if PowerOnReset and (address >= $FF80)
          then
            ReadMem := memory[$8F80 + (address and $7F)]
          else
            ReadMem := memory[address] ;
        exit ;
      end;
  { I/O }
  case (address shr 9) and $07 of
    0, 1 : begin
             address := address and $A00F ;
             data := VIA1.Read(address and $0F) ;
           end;
    2    : begin
             address := address and $A41F ;
             data := RIOT.Read(address and $1F, CycleCount) ;
           end;
    3    : begin
             address := address and $A67F ;
             data := memory[address] ;
           end;
    4, 5 : begin
             address := address and $A80F ;
             data := VIA2.Read(address and $0F) ;
           end;
  else
    begin
      address := address and $AC0F ;
      data := VIA3.Read(address and $0F) ;
    end;
  end;
  { for display in the debugger }
  memory[address] := data ;
  ReadMem := data ;
end;

procedure WriteSystemRAM(address : word; data : byte) ;

{ protected when PA0 of 6522 #3 is low }

begin
  if ((VIA3.DDRA and $01) <> 0) and ((VIA3.ORA and $01) = 0)
    then
      exit ;
  address := address and $7F ;
  memory[aSYSRAM + address] := data ;
  memory[$FF80 + address] := data ;
end;

procedure writeMem(address : word ; data: byte) ;
var
  pins : byte ;
begin
  if watches_enabled
    then
      CheckWatches(address) ;
  if (address and $F000) <> $A000
    then
      begin
        if address >= $FF80
          then
            WriteSystemRAM(address, data)
        else if not IsROM(address)
          then
            memory[address] := data ;
        exit ;
      end;
  { I/O }
  case (address shr 9) and $07 of
    0, 1 : begin
             address := address and $A00F ;
             VIA1.Write(address and $0F, data) ;
             memory[address] := data ;
             if (address and $0F) = VIA_PCR
               then
                 begin
                   { CA2 low ends power on reset, CB2 is the motor }
                   if not VIA1.CA2
                     then
                       PowerOnReset := false ;
                   Cassette.SetMotor(((data and $E0) = $E0), CycleCount) ;
                 end;
           end;
    2    : begin
             address := address and $A41F ;
             RIOT.Write(address and $1F, data, CycleCount) ;
             memory[address] := data ;
             if (address and $04) = 0
               then
                 Display ;
           end;
    3    : WriteSystemRAM(address, data) ;
    4, 5 : begin
             address := address and $A80F ;
             VIA2.Write(address and $0F, data) ;
             memory[address] := data ;
           end;
  else
    begin
      address := address and $AC0F ;
      VIA3.Write(address and $0F, data) ;
      memory[address] := data ;
      { debug flip-flop, PA4 low is on, PA5 low is off }
      pins := VIA3.ORA or (VIA3.DDRA xor $FF) ;
      if (pins and $10) = 0
        then
          DebugOn := true
      else if (pins and $20) = 0
        then
          DebugOn := false ;
    end;
  end;
end;

{ ---- console instead of a terminal on the CRT or TTY connector ---- }

procedure ReturnFromSubroutine ;
begin
  inc(SP) ;
  PC := memory[$0100 + SP] ;
  inc(SP) ;
  PC := (PC or (memory[$0100 + SP] shl 8)) + 1 ;
end;

procedure SetCarry(value : boolean) ;
begin
  if value
    then
      Processor_Status := Processor_Status or Carrybit
    else
      Processor_Status := Processor_Status and (not Carrybit) ;
end;

function ConsoleIO : boolean ;

{ true if the routine at PC has been done here }

var
  kar     : char ;
  WasText : boolean ;

begin
  ConsoleIO := true ;
  cycles := 6 ;
  case PC of
    INTCHR : begin
               kar := chr(0) ;
               WasText := LoadTextOpen ;
               if KeyAvailable
                 then
                   kar := VT_Readkey ;
               { the console adds a line feed at the end of a text file }
               if WasText and (not LoadTextOpen)
                 then
                   kar := chr(0) ;
               if kar <> chr(0)
                 then
                   begin
                     A := ord(kar) and $7F ;
                     if (memory[TECHO] and $80) <> 0
                       then
                         OutChar(chr(A)) ;
                     SetZero(A = 0) ;
                     SetNegative(false) ;
                     ReturnFromSubroutine ;
                   end
                 else
                   begin
                     { stay here until a key is pressed }
                     cycles := 20 ;
                     Idle := true ;
                   end ;
             end ;
    TOUT   : begin
               memory[$F9] := A ;
               OutChar(chr(A and $7F)) ;
               ReturnFromSubroutine ;
             end ;
    TSTAT  : begin
               { carry set if a key is pressed, the key is lost as on a real
                 SYM-1. A text file or pasted text is not a pressed key }
               SetCarry(false) ;
               if VT_Break
                 then
                   begin
                     VT_Break := false ;
                     if KeyAvailable and (not LoadTextOpen)
                       then
                         VT_Readkey ;
                     SetCarry(true) ;
                   end
               else if KeyAvailable and (not LoadTextOpen) and (not VT_Pasting)
                 then
                   begin
                     VT_Readkey ;
                     SetCarry(true) ;
                   end ;
               ReturnFromSubroutine ;
             end ;
    BAUD   : begin
               memory[SDBYT] := $01 ; { 4800 baud }
               ReturnFromSubroutine ;
             end ;
    SWLP   : PC := LOGON ;
  else
    ConsoleIO := false ;
  end;
end;

{ ---- one instruction ---- }

procedure Onestep ;

var
  OldPC : word ;

begin
  Idle := false ;
  OldPC := PC ;
  if TTY_on and ((PC and $FE00) = $8A00) and ConsoleIO
    then
      begin
        CycleCount := CycleCount + cycles ;
        TotalCycles := TotalCycles + cycles ;
      end
    else
      begin
        Onestep65 ;
        CycleCount := CycleCount + cycles ;
        TotalCycles := TotalCycles + cycles ;
        DoCheckProfiler(opcode) ;
      end ;
  VIA1.Tick(cycles) ;
  VIA2.Tick(cycles) ;
  VIA3.Tick(cycles) ;
  cycles := 0 ;
  if DebugOn and ((OldPC and $F000) <> $8000)
    then
      { NMI after each instruction outside the monitor }
      NMI6502
  else if ((Processor_Status and Interruptbit) = 0) and
          (VIA1.IRQ or VIA2.IRQ or VIA3.IRQ)
    then
      IRQ ;
  { 7 cycles if there was an interrupt }
  if cycles > 0
    then
      begin
        CycleCount := CycleCount + cycles ;
        TotalCycles := TotalCycles + cycles ;
        VIA1.Tick(cycles) ;
        VIA2.Tick(cycles) ;
        VIA3.Tick(cycles) ;
      end ;
end ;

{ ---- reset ---- }

procedure PressRST ;

begin
  VIA1.Reset ;
  VIA2.Reset ;
  VIA3.Reset ;
  RIOT.Reset ;
  Cassette.SetMotor(false, CycleCount) ;
  DebugOn := false ;
  KeyIn  := 0 ;
  KeyOut := 0 ;
  KeyNow := SYMnokey ;
  PowerOnReset := true ;
  Reset6502 ;
end;

procedure LoadMonitorROM ;
var
  cnt : integer ;
begin
  if MonitorVersion = 10
    then
      for cnt := 0 to symmon10size - 1 do
        memory[symmon10load + cnt] := symmon10[cnt]
    else
      for cnt := 0 to symmon11size - 1 do
        memory[symmon11load + cnt] := symmon11[cnt] ;
end;

procedure ResetSYM ;
var
  cnt : integer ;
begin
  { clear RAM memory areas }
  for cnt := 0 to $FFFF do
    memory[cnt] := 0 ;
  { clear Processor state to known values }
  A := 0 ;
  X := 0 ;
  Y := 0 ;
  SP := $FF ;
  Processor_Status := Interruptbit ;
  { load ROMs }
  LoadSYMConfig ;
  LoadMonitorROM ;
  if BasicInstalled
    then
      for cnt := 0 to basicromsize - 1 do
        memory[basicromload + cnt] := basicrom[cnt] ;
  if RaeInstalled
    then
      begin
        for cnt := 0 to raerom1size - 1 do
          memory[raerom1load + cnt] := raerom1[cnt] ;
        for cnt := 0 to raerom2size - 1 do
          memory[raerom2load + cnt] := raerom2[cnt] ;
      end;
  StopRunkey := true ;
  stoprun := true ;
  PressRST ;
end;

initialization
  VIA1 := TVIA6522.Create ;
  VIA2 := TVIA6522.Create ;
  VIA3 := TVIA6522.Create ;
  RIOT := TRIOT6532.Create ;
  Cassette := TCassette.Create ;
  VIA1.InputA := @VIA1InputA ;
  VIA1.InputB := @VIA1InputB ;
  RIOT.InputA := @RIOTInputA ;
  RIOT.InputB := @RIOTInputB ;
  BasicInstalled := true ;
  RaeInstalled   := true ;
  MonitorVersion := 11 ;
  KeyNow := SYMnokey ;

finalization
  VIA1.Free ;
  VIA2.Free ;
  VIA3.Free ;
  RIOT.Free ;
  Cassette.Free ;

end.
