unit uriot6532;

{
  6532 RIOT, I/O and timer. The 128 bytes of RAM are left to the simulator

  MIT License

  Copyright (c) 2026 Hans Otten

  Registers, address lines A0 - A4

    A2 = 0      0 DRA, 1 DDRA, 2 DRB, 3 DDRB
    A2 = 1 read    A0 = 0 timer, A0 = 1 interrupt flags (bit 7 timer)
    A2 = 1 write   A4 = 1 timer, A1 A0 = divide by 1, 8, 64, 1024
                   A4 = 0 edge detect on PA7, not emulated

  The timer is calculated from the cycle counter at a read, so there is
  no work to do after each instruction.
}

{$mode objfpc}{$H+}

interface

type
  TRIOTInput = function : byte ;

  { TRIOT6532 }

  TRIOT6532 = class
  private
    FTimerValue   : integer ;
    FTimerDivisor : integer ;
    FTimerStart   : int64 ;
    FFlagRead     : boolean ;
  public
    DRA, DDRA, DRB, DDRB : byte ;
    InputA, InputB       : TRIOTInput ;
    constructor Create ;
    procedure Reset ;
    function  Read(reg : byte; now : int64) : byte ;
    procedure Write(reg, data : byte; now : int64) ;
    function  TimerValue(now : int64) : byte ;
    function  TimerFlag(now : int64) : boolean ;
    function  OutA : byte ;
    function  OutB : byte ;
  end;

implementation

const
  divisors : array[0..3] of integer = (1, 8, 64, 1024) ;

constructor TRIOT6532.Create ;
begin
  inherited Create ;
  InputA := nil ;
  InputB := nil ;
  FTimerValue   := $FF ;
  FTimerDivisor := 1024 ;
  FTimerStart   := 0 ;
  FFlagRead     := false ;
  Reset ;
end;

procedure TRIOT6532.Reset ;
begin
  DRA  := 0 ;
  DDRA := 0 ;
  DRB  := 0 ;
  DDRB := 0 ;
end;

function TRIOT6532.OutA : byte ;
begin
  OutA := DRA and DDRA ;
end;

function TRIOT6532.OutB : byte ;
begin
  OutB := DRB and DDRB ;
end;

function TRIOT6532.TimerFlag(now : int64) : boolean ;
begin
  TimerFlag := (now - FTimerStart) > int64(FTimerValue) * FTimerDivisor ;
end;

function TRIOT6532.TimerValue(now : int64) : byte ;
var
  elapsed, endtime : int64 ;
begin
  elapsed := now - FTimerStart ;
  endtime := int64(FTimerValue) * FTimerDivisor ;
  if elapsed <= endtime
    then
      TimerValue := FTimerValue - (elapsed div FTimerDivisor)
    else
      { after zero the timer counts down at the clock rate }
      TimerValue := byte((-(elapsed - endtime)) and $FF) ;
end;

function TRIOT6532.Read(reg : byte; now : int64) : byte ;
var
  inp : byte ;
begin
  if (reg and $04) = 0
    then
      case reg and $03 of
        0 : begin
              inp := $FF ;
              if assigned(InputA)
                then
                  inp := InputA() ;
              Read := (DRA and DDRA) or (inp and (DDRA xor $FF)) ;
            end;
        1 : Read := DDRA ;
        2 : begin
              inp := $FF ;
              if assigned(InputB)
                then
                  inp := InputB() ;
              Read := (DRB and DDRB) or (inp and (DDRB xor $FF)) ;
            end;
      else
        Read := DDRB ;
      end
  else if (reg and $01) = 0
    then
      begin
        Read := TimerValue(now) ;
        FFlagRead := TimerFlag(now) ;
      end
  else if TimerFlag(now) and (not FFlagRead)
    then
      Read := $80
  else
    Read := 0 ;
end;

procedure TRIOT6532.Write(reg, data : byte; now : int64) ;
begin
  if (reg and $04) = 0
    then
      case reg and $03 of
        0 : DRA  := data ;
        1 : DDRA := data ;
        2 : DRB  := data ;
        3 : DDRB := data ;
      end
  else if (reg and $10) <> 0
    then
      begin
        FTimerValue   := data ;
        FTimerDivisor := divisors[reg and $03] ;
        FTimerStart   := now ;
        FFlagRead     := false ;
      end;
end;

end.
