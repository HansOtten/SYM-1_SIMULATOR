unit uvia6522;

{
  6522 VIA, versatile interface adapter

  MIT License

  Copyright (c) 2026 Hans Otten

  Emulated:
    ports A and B with data direction registers
    timer 1 one-shot and free running, output on PB7
    timer 2 one-shot
    CA2 and CB2 as manual output (PCR modes 110 and 111)
    interrupt flags and interrupt enable
  Not emulated:
    shift register, input latches, handshake and pulse modes, counting
    pulses on PB6 with timer 2

  No dependency on a simulator, so useful for the SYM-1 and the AIM 65
}

{$mode objfpc}{$H+}

interface

const
  { registers }
  VIA_ORB  = $0 ;
  VIA_ORA  = $1 ;
  VIA_DDRB = $2 ;
  VIA_DDRA = $3 ;
  VIA_T1CL = $4 ;
  VIA_T1CH = $5 ;
  VIA_T1LL = $6 ;
  VIA_T1LH = $7 ;
  VIA_T2CL = $8 ;
  VIA_T2CH = $9 ;
  VIA_SR   = $A ;
  VIA_ACR  = $B ;
  VIA_PCR  = $C ;
  VIA_IFR  = $D ;
  VIA_IER  = $E ;
  VIA_ORA2 = $F ; { port A without handshake }

  VIA_INT_T1 = $40 ;
  VIA_INT_T2 = $20 ;

type
  { returns the level of the input pins, called at a read of the port }
  TVIAInput = function : byte ;

  { TVIA6522 }

  TVIA6522 = class
  private
    FT1Counter,
    FT2Counter   : integer ;
    FT1Latch     : integer ;
    FT2LatchLow  : byte ;
    FT1Active,
    FT2Active    : boolean ; { interrupt flag not yet set in one-shot mode }
    FPB7         : byte ;    { timer 1 output }
  public
    ORA, ORB, DDRA, DDRB,
    ACR, PCR, SR, IFR, IER : byte ;
    InputA, InputB         : TVIAInput ;

    constructor Create ;
    procedure Reset ;
    function  Read(reg : byte) : byte ;
    procedure Write(reg, data : byte) ;
    procedure Tick(cycles : integer) ;
    function  IRQ : boolean ;
    { level on the pins }
    function  PinsA : byte ;
    function  PinsB : byte ;
    { output pins only, inputs are 0 }
    function  OutA  : byte ;
    function  OutB  : byte ;
    { CA2 and CB2 are high unless programmed as output with level low }
    function  CA2 : boolean ;
    function  CB2 : boolean ;
  end;

implementation

constructor TVIA6522.Create ;
begin
  inherited Create ;
  InputA := nil ;
  InputB := nil ;
  FT1Latch := 0 ;
  FT2LatchLow := 0 ;
  FT1Counter := 0 ;
  FT2Counter := 0 ;
  Reset ;
end;

procedure TVIA6522.Reset ;
{ clears all registers, except timers and shift register }
begin
  ORA  := 0 ;
  ORB  := 0 ;
  DDRA := 0 ;
  DDRB := 0 ;
  ACR  := 0 ;
  PCR  := 0 ;
  IFR  := 0 ;
  IER  := 0 ;
  FT1Active := false ;
  FT2Active := false ;
  FPB7 := $80 ;
end;

function TVIA6522.PinsA : byte ;
var
  inp : byte ;
begin
  inp := $FF ;
  if assigned(InputA)
    then
      inp := InputA() ;
  PinsA := (ORA and DDRA) or (inp and (DDRA xor $FF)) ;
end;

function TVIA6522.PinsB : byte ;
var
  inp : byte ;
begin
  inp := $FF ;
  if assigned(InputB)
    then
      inp := InputB() ;
  PinsB := OutB or (inp and (DDRB xor $FF)) ;
end;

function TVIA6522.OutA : byte ;
begin
  OutA := ORA and DDRA ;
end;

function TVIA6522.OutB : byte ;
var
  outp : byte ;
begin
  outp := ORB and DDRB ;
  { PB7 is the output of timer 1 }
  if ((ACR and $80) <> 0) and ((DDRB and $80) <> 0)
    then
      outp := (outp and $7F) or FPB7 ;
  OutB := outp ;
end;

function TVIA6522.CA2 : boolean ;
begin
  CA2 := (PCR and $0E) <> $0C ;
end;

function TVIA6522.CB2 : boolean ;
begin
  CB2 := (PCR and $E0) <> $C0 ;
end;

function TVIA6522.IRQ : boolean ;
begin
  IRQ := (IFR and IER and $7F) <> 0 ;
end;

function TVIA6522.Read(reg : byte) : byte ;
begin
  case reg and $0F of
    VIA_ORB  : begin
                 IFR := IFR and $E7 ;
                 Read := PinsB ;
               end;
    VIA_ORA  : begin
                 IFR := IFR and $FC ;
                 Read := PinsA ;
               end;
    VIA_ORA2 : Read := PinsA ;
    VIA_DDRB : Read := DDRB ;
    VIA_DDRA : Read := DDRA ;
    VIA_T1CL : begin
                 IFR := IFR and (not VIA_INT_T1) ;
                 Read := FT1Counter and $FF ;
               end;
    VIA_T1CH : Read := (FT1Counter shr 8) and $FF ;
    VIA_T1LL : Read := FT1Latch and $FF ;
    VIA_T1LH : Read := (FT1Latch shr 8) and $FF ;
    VIA_T2CL : begin
                 IFR := IFR and (not VIA_INT_T2) ;
                 Read := FT2Counter and $FF ;
               end;
    VIA_T2CH : Read := (FT2Counter shr 8) and $FF ;
    VIA_SR   : Read := SR ;
    VIA_ACR  : Read := ACR ;
    VIA_PCR  : Read := PCR ;
    VIA_IFR  : if IRQ
                 then
                   Read := IFR or $80
                 else
                   Read := IFR and $7F ;
    VIA_IER  : Read := IER or $80 ;
  else
    Read := $FF ;
  end;
end;

procedure TVIA6522.Write(reg, data : byte) ;
begin
  case reg and $0F of
    VIA_ORB  : begin
                 IFR := IFR and $E7 ;
                 ORB := data ;
               end;
    VIA_ORA  : begin
                 IFR := IFR and $FC ;
                 ORA := data ;
               end;
    VIA_ORA2 : ORA := data ;
    VIA_DDRB : DDRB := data ;
    VIA_DDRA : DDRA := data ;
    VIA_T1CL,
    VIA_T1LL : FT1Latch := (FT1Latch and $FF00) or data ;
    VIA_T1LH : begin
                 FT1Latch := (FT1Latch and $00FF) or (data shl 8) ;
                 IFR := IFR and (not VIA_INT_T1) ;
               end;
    VIA_T1CH : begin
                 FT1Latch   := (FT1Latch and $00FF) or (data shl 8) ;
                 FT1Counter := FT1Latch ;
                 FT1Active  := true ;
                 FPB7       := 0 ;
                 IFR := IFR and (not VIA_INT_T1) ;
               end;
    VIA_T2CL : FT2LatchLow := data ;
    VIA_T2CH : begin
                 FT2Counter := (data shl 8) or FT2LatchLow ;
                 FT2Active  := true ;
                 IFR := IFR and (not VIA_INT_T2) ;
               end;
    VIA_SR   : SR  := data ;
    VIA_ACR  : ACR := data ;
    VIA_PCR  : PCR := data ;
    VIA_IFR  : IFR := IFR and (not data) and $7F ;
    VIA_IER  : if (data and $80) <> 0
                 then
                   IER := IER or (data and $7F)
                 else
                   IER := IER and (not data) and $7F ;
  end;
end;

procedure TVIA6522.Tick(cycles : integer) ;
begin
  FT1Counter := FT1Counter - cycles ;
  if FT1Counter < 0
    then
      begin
        if FT1Active
          then
            begin
              IFR := IFR or VIA_INT_T1 ;
              FPB7 := FPB7 xor $80 ;
            end;
        if (ACR and $40) <> 0
          then
            { free running, reload from latch, period is latch + 2 }
            while FT1Counter < 0 do
              FT1Counter := FT1Counter + FT1Latch + 2
          else
            begin
              FT1Active := false ;
              FT1Counter := FT1Counter and $FFFF ;
            end;
      end;
  { timer 2 stands still when counting pulses on PB6 }
  if (ACR and $20) = 0
    then
      begin
        FT2Counter := FT2Counter - cycles ;
        if FT2Counter < 0
          then
            begin
              if FT2Active
                then
                  IFR := IFR or VIA_INT_T2 ;
              FT2Active := false ;
              FT2Counter := FT2Counter and $FFFF ;
            end;
      end;
end;

end.
