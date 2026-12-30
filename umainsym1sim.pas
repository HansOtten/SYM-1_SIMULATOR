unit umainsym1sim;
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
  SOFTWARE

  }
{ Main form of the SYM-1 simulator: display, keypad, application ports }

{$mode objfpc}{$H+}

interface

uses
   Classes, SysUtils, Types, Forms, Controls, Graphics, Dialogs, StdCtrls,
   Buttons, ExtCtrls, LCLtype, Menus, FileUtil, LCLIntf, LazSerial ;

  const
    version = 'SYM-1 Simulator V0.1 Hans Otten 2026' ;
    maxbuf  = 64 ; {maximum number of multiparts in file }

 type
   Tleds = array[1 .. 7] of boolean ;   { LED segments a -g }
  { TfSYM1SIM }
  TfSYM1SIM = class(TForm)
    istop: TImage;
    Irun: TImage;
    ImagePB7on: TImage;
    ImagePA5off: TImage;
    ImagePB0off: TImage;
    ImagePB4SwOn: TImage;
    ImagePB0SwOff: TImage;
    ImagePB1SwOn: TImage;
    ImagePB2SwOff: TImage;
    ImagePB2SwOn: TImage;
    ImagePB1SwOff: TImage;
    ImagePB0SwOn: TImage;
    ImagePB3SwOff: TImage;
    ImagePB4SwOff: TImage;
    ImagePB6SwOff: TImage;
    ImagePB5SwOff: TImage;
    ImagePB7SwOff: TImage;
    ImagePB4off: TImage;
    ImagePB3on: TImage;
    ImagePB5on: TImage;
    ImagePB1off: TImage;
    ImagePB2off: TImage;
    ImagePB6on: TImage;
    ImagePB3off: TImage;
    ImagePB5off: TImage;
    ImagePB6off: TImage;
    ImagePB7off: TImage;
    ImagePB1on: TImage;
    ImagePB0on: TImage;
    ImagePB2on: TImage;
    ImagePB7SwOn: TImage;
    ImagePB5SwOn: TImage;
    ImagePB6SwOn: TImage;
    ImagePB3SwOn: TImage;
    ImagePB4on: TImage;
    ImagePA6SwOn: TImage;
    ImagePA2SwOn: TImage;
    ImagePA7SwOn: TImage;
    ImagePA5SwOn: TImage;
    ImagePA4SwOff: TImage;
    ImagePA7SwOff: TImage;
    ImagePA5SwOff: TImage;
    ImagePA6SwOff: TImage;
    ImagePA5on: TImage;
    ImagePA3SwOff: TImage;
    ImagePA0on: TImage;
    ImagePA3off: TImage;
    ImagePA2on: TImage;
    ImagePA2off: TImage;
    ImagePA6on: TImage;
    ImagePA4off: TImage;
    ImagePA0SwOn: TImage;
    ImagePA7off: TImage;
    ImagePA1off: TImage;
    ImagePA0off: TImage;
    ImagePA6off: TImage;
    ImagePA7on: TImage;
    ImagePA1on: TImage;
    ImagePA3on: TImage;
    ImagePA4on: TImage;
    ImagePA0SwOff: TImage;
    ImagePA1SwOn: TImage;
    ImagePA2SwOff: TImage;
    ImagePA4SwOn: TImage;
    ImagePA1SwOff: TImage;
    ImagePA3SwOn: TImage;
    lpanumber1: TStaticText;
    lpanumber2: TStaticText;
    lpanumber3: TStaticText;
    lpanumber4: TStaticText;
    lpanumber5: TStaticText;
    lpanumber6: TStaticText;
    lpanumber7: TStaticText;
    lpbnumber0: TStaticText;
    lpbnumber1: TStaticText;
    lpbnumber2: TStaticText;
    lpbnumber3: TStaticText;
    lpbnumber4: TStaticText;
    lpbnumber5: TStaticText;
    lpbnumber6: TStaticText;
    lpbnumber7: TStaticText;
    lpanumber0: TStaticText;
    SerialPort: TLazSerial;
    LPB: TStaticText;
    MainMenu: TMainMenu;
    MenuAbout: TMenuItem;
    MenuFile: TMenuItem;
    menuHelp: TMenuItem;
    MDebugger: TMenuItem;
    MStop: TMenuItem;
    MRun: TMenuItem;
    MWsettings: TMenuItem;
    MenuWindows: TMenuItem;
    MCheckforUpdate: TMenuItem;
    mSettings: TMenuItem;
    MSYM1manual: TMenuItem;
    mwconsole: TMenuItem;
    mwfilesave: TMenuItem;
    mwfileload: TMenuItem;
    Mwsymboltable: TMenuItem;
    mprofiler: TMenuItem;
    Mwwatch: TMenuItem;
    Mwdebugger: TMenuItem;
    mHelpfile: TMenuItem;
    MTTYConsoleOff: TMenuItem;
    mloadtext: TMenuItem;
    msavetext: TMenuItem;
    mstopsavetext: TMenuItem;
    mTTYConsoleOn: TMenuItem;
    MFileLoad: TMenuItem;
    MFileSave: TMenuItem;
    MenuSimulator: TMenuItem;
    MExit: TMenuItem;
    MReset: TMenuItem;
    DialogOpenTextfile: TOpenDialog;
    OpenDialogBin: TOpenDialog;
    OpenDialogHEX: TOpenDialog;
    OpenDialog3Papertape: TOpenDialog;
    DialogSaveText: TSaveDialog;
    SaveDialogBIN: TSaveDialog;
    SaveDialogHEX: TSaveDialog;
    SaveDialogPapertape: TSaveDialog;
    Mdebug: TMenuItem;
    LPA: TStaticText;
    SelectDefaultDirectoryDialog: TSelectDirectoryDialog;
    tty_status: TStaticText;
    lrunstop: TStaticText;
    tty_switch: TSpeedButton;
    TTY_switch_on: TImage;
    led1b: TImage;
    led1c: TImage;
    led1d: TImage;
    led1e: TImage;
    led1f: TImage;
    led6f: TImage;
    led5f: TImage;
    led4f: TImage;
    led3f: TImage;
    led2f: TImage;
    led6e: TImage;
    led5e: TImage;
    led4e: TImage;
    led3e: TImage;
    led2e: TImage;
    led6d: TImage;
    led5d: TImage;
    led4d: TImage;
    led3d: TImage;
    led2d: TImage;
    led6c: TImage;
    led5c: TImage;
    led4c: TImage;
    led3c: TImage;
    led2c: TImage;
    led6b: TImage;
    led5b: TImage;
    led4b: TImage;
    led3b: TImage;
    led2b: TImage;
    led6a: TImage;
    led5a: TImage;
    led4a: TImage;
    led3a: TImage;
    led2a: TImage;
    led2g: TImage;
    LED2: TImage;
    led1a: TImage;
    led6g: TImage;
    led5g: TImage;
    led4g: TImage;
    led3g: TImage;
    LED3: TImage;
    LED4: TImage;
    LED5: TImage;
    LED1: TImage;
    LED6: TImage;
    led1g: TImage;
    TTY_switch_off: TImage;
    Keypad: TPaintBox;
    Logo: TPaintBox;
    ldp1: TShape;
    ldp2: TShape;
    ldp3: TShape;
    ldp4: TShape;
    ldp5: TShape;
    ldp6: TShape;
    MCassette: TMenuItem;
    MTapeRewind: TMenuItem;
    MTapeNew: TMenuItem;
    MTapeLoad: TMenuItem;
    MTapeSave: TMenuItem;
    MTapeStatus: TMenuItem;
    DialogTapeLoad: TOpenDialog;
    DialogTapeSave: TSaveDialog;
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure FormKeyPress(Sender: TObject; var Key: char);
    procedure ImagePA0SwOffClick(Sender: TObject);
    procedure ImagePA0SwOnClick(Sender: TObject);
    procedure ImagePA1SwOffClick(Sender: TObject);
    procedure ImagePA1SwOnClick(Sender: TObject);
    procedure ImagePA2SwOffClick(Sender: TObject);
    procedure ImagePA2SwOnClick(Sender: TObject);
    procedure ImagePA3SwOffClick(Sender: TObject);
    procedure ImagePA3SwOnClick(Sender: TObject);
    procedure ImagePA4SwOffClick(Sender: TObject);
    procedure ImagePA4SwOnClick(Sender: TObject);
    procedure ImagePA5SwOffClick(Sender: TObject);
    procedure ImagePA5SwOnClick(Sender: TObject);
    procedure ImagePA6SwOffClick(Sender: TObject);
    procedure ImagePA6SwOnClick(Sender: TObject);
    procedure ImagePA7SwOffClick(Sender: TObject);
    procedure ImagePA7SwOnClick(Sender: TObject);
    procedure ImagePB0SwOffClick(Sender: TObject);
    procedure ImagePB0SwOnClick(Sender: TObject);
    procedure ImagePB1SwOffClick(Sender: TObject);
    procedure ImagePB1SwOnClick(Sender: TObject);
    procedure ImagePB2SwOffClick(Sender: TObject);
    procedure ImagePB2SwOnClick(Sender: TObject);
    procedure ImagePB3SwOffClick(Sender: TObject);
    procedure ImagePB3SwOnClick(Sender: TObject);
    procedure ImagePB4SwOffClick(Sender: TObject);
    procedure ImagePB4SwOnClick(Sender: TObject);
    procedure ImagePB5SwOffClick(Sender: TObject);
    procedure ImagePB5SwOnClick(Sender: TObject);
    procedure ImagePB6SwOffClick(Sender: TObject);
    procedure ImagePB6SwOnClick(Sender: TObject);
    procedure ImagePB7SwOffClick(Sender: TObject);
    procedure ImagePB7SwOnClick(Sender: TObject);
    procedure IrunClick(Sender: TObject);
    procedure istopClick(Sender: TObject);
    procedure KeypadMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure KeypadMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure KeypadPaint(Sender: TObject);
    procedure LogoPaint(Sender: TObject);
    procedure MCassetteClick(Sender: TObject);
    procedure MCheckforUpdateClick(Sender: TObject);
    procedure MDebuggerClick(Sender: TObject);
    procedure MdefaultworkdirectoryClick(Sender: TObject);
    procedure menuAboutClick(Sender: TObject);
    procedure MExitClick(Sender: TObject);
    procedure MdebugClick(Sender: TObject);
    procedure MFileLoadClick(Sender: TObject);
    procedure MFileSaveClick(Sender: TObject);
    procedure mHelpfileClick(Sender: TObject);
    procedure MSYM1manualClick(Sender: TObject);
    procedure mloadtextClick(Sender: TObject);
    procedure mprofilerClick(Sender: TObject);
    procedure MResetClick(Sender: TObject);
    procedure MRunClick(Sender: TObject);
    procedure msavetextClick(Sender: TObject);
    procedure mSettingsClick(Sender: TObject);
    procedure MStopClick(Sender: TObject);
    procedure mstopsavetextClick(Sender: TObject);
    procedure MTapeLoadClick(Sender: TObject);
    procedure MTapeNewClick(Sender: TObject);
    procedure MTapeRewindClick(Sender: TObject);
    procedure MTapeSaveClick(Sender: TObject);
    procedure MTTYConsoleOffClick(Sender: TObject);
    procedure mTTYConsoleOnClick(Sender: TObject);
    procedure mwconsoleClick(Sender: TObject);
    procedure MwdebuggerClick(Sender: TObject);
    procedure mwfileloadClick(Sender: TObject);
    procedure mwfilesaveClick(Sender: TObject);
    procedure MWsettingsClick(Sender: TObject);
    procedure MwsymboltableClick(Sender: TObject);
    procedure MwwatchClick(Sender: TObject);
    procedure SerialPortRxData(Sender: TObject);
    procedure TTY_switch_offClick(Sender: TObject);
    procedure TTY_switch_onClick(Sender: TObject);

  private
    KeyDrawn   : integer ;     { key shown as pressed }
    KeyOfMouse : integer ;
  public
    procedure ApplySerialPortConfig;
    procedure SaveSerialPortConfig;
    procedure ApplySlowDownSetting;
    procedure RefreshBoard;

  end;

var
  fSYM1SIM: TfSYM1SIM ;

  SerialOut   : boolean ; {if false console used }
  first_run_TTY,
  TTY_on      : boolean ; { terminal instead of keypad and display }
  SlowDown    : boolean ;

  SaveTextFile     : file of byte ;
  LoadTextFilename,
  SaveTExtFilename : string ;
  SaveTextOpen     : boolean ;
  ResetKeyPressed  : boolean ;
  Stoprunkey       : boolean ;

  procedure ShowLED(lednumber : integer; segments : integer) ;
  procedure LED0toF(lednumber : integer; pattern : Tleds) ;
  procedure ShowLEDoff(lednumber : integer) ;

  procedure ShowPAleds(PAledstatus : integer) ;
  procedure ShowPBleds(PBledstatus : integer) ;

  function GetPAswitches : integer ;
  function GetPBswitches : integer ;
  procedure SwitchTTYon ;
  procedure SwitchTTYoff ;
  procedure DoRun ;

implementation
{$R *.lfm}

uses
   uconsole, u6502CPU, udebugwindow, uwatchbreak,uprofiler,
   usymboltable, usym1, ufilesave, ufileload, usettings, uconfig ;

type
  TKeyKind = (kkHex, kkFunction, kkShift, kkReset) ;
  TSYMkey = record
    upper, lower : string ;
    code         : integer ;
    kind         : TKeyKind ;
  end;

const
  RefreshTime = 20000 ; { cycles between two updates of the display }

  { the keypad of the SYM-1, upper text is with SHIFT }
  SYMkeys : array[0..6, 0..3] of TSYMkey = (
    ((upper: 'LD 1' ; lower: 'LD 2' ; code: SYMkeyLD2;  kind: kkFunction),
     (upper: 'SAV 1'; lower: 'SAV 2'; code: SYMkeySAV2; kind: kkFunction),
     (upper: ''     ; lower: 'RST'  ; code: SYMkeyRST;  kind: kkReset),
     (upper: 'DEBUG'; lower: 'ON'   ; code: SYMkeyDEBUGON; kind: kkReset)),
    ((upper: 'LD P' ; lower: 'GO'   ; code: SYMkeyGO;   kind: kkFunction),
     (upper: 'SAV P'; lower: 'REG'  ; code: SYMkeyREG;  kind: kkFunction),
     (upper: 'WP'   ; lower: 'MEM'  ; code: SYMkeyMEM;  kind: kkFunction),
     (upper: 'DEBUG'; lower: 'OFF'  ; code: SYMkeyDEBUGOFF; kind: kkReset)),
    ((upper: 'S DBL'; lower: 'CR'   ; code: SYMkeyCR;   kind: kkFunction),
     (upper: '+'    ; lower: '-'    ; code: SYMkeyMINUS; kind: kkFunction),
     (upper: '<'    ; lower: '>'    ; code: SYMkeyARROW; kind: kkFunction),
     (upper: ''     ; lower: 'SHIFT'; code: SYMkeySHIFT; kind: kkShift)),
    ((upper: 'CALC' ; lower: 'C'    ; code: $03; kind: kkHex),
     (upper: 'DEP'  ; lower: 'D'    ; code: $0B; kind: kkHex),
     (upper: 'EXEC' ; lower: 'E'    ; code: $13; kind: kkHex),
     (upper: 'FILL' ; lower: 'F'    ; code: $1B; kind: kkHex)),
    ((upper: 'JUMP' ; lower: '8'    ; code: $02; kind: kkHex),
     (upper: 'VER'  ; lower: '9'    ; code: $0A; kind: kkHex),
     (upper: 'ASCII'; lower: 'A'    ; code: $12; kind: kkHex),
     (upper: 'B MOV'; lower: 'B'    ; code: $1A; kind: kkHex)),
    ((upper: 'USR 4'; lower: '4'    ; code: $01; kind: kkHex),
     (upper: 'USR 5'; lower: '5'    ; code: $09; kind: kkHex),
     (upper: 'USR 6'; lower: '6'    ; code: $11; kind: kkHex),
     (upper: 'USR 7'; lower: '7'    ; code: $19; kind: kkHex)),
    ((upper: 'USR 0'; lower: '0'    ; code: $00; kind: kkHex),
     (upper: 'USR 1'; lower: '1'    ; code: $08; kind: kkHex),
     (upper: 'USR 2'; lower: '2'    ; code: $10; kind: kkHex),
     (upper: 'USR 3'; lower: '3'    ; code: $18; kind: kkHex))) ;

var
  LastPA, LastPB : integer ;
  LastDigits     : array[0..5] of integer ;
  LastRefresh    : int64 ;

procedure ShowPAleds(PAledstatus : integer) ;

begin
  with fSYM1SIM do
    begin
      if (PAledstatus AND $01) <> 0
        then
          begin
            ImagePA0On.visible  := true ;
            ImagePA0Off.visible := false ;
          end
        else
          begin
            ImagePA0On.visible :=  false;
            ImagePA0Off.visible:=  true ;
          end ;
      if (PAledstatus AND $02) <> 0
        then
          begin
            ImagePA1On.visible  := true ;
            ImagePA1Off.visible := false ;
          end
        else
          begin
            ImagePA1On.visible :=  false;
            ImagePA1Off.visible:=  true ;
          end ;
      if (PAledstatus AND $04) <> 0
        then
          begin
            ImagePA2On.visible  := true ;
            ImagePA2Off.visible := false ;
          end
        else
          begin
            ImagePA2On.visible :=  false;
            ImagePA2Off.visible:=  true ;
          end ;
      if (PAledstatus AND $08) <> 0
        then
          begin
            ImagePA3On.visible  := true ;
            ImagePA3Off.visible := false ;
          end
        else
          begin
            ImagePA3On.visible :=  false;
            ImagePA3Off.visible:=  true ;
          end ;
      if (PAledstatus AND $10) <> 0
        then
          begin
            ImagePA4On.visible  := true ;
            ImagePA4Off.visible := false ;
          end
        else
          begin
            ImagePA4On.visible :=  false;
            ImagePA4Off.visible:=  true ;
          end ;
      if (PAledstatus AND $20) <> 0
        then
          begin
            ImagePA5On.visible  := true ;
            ImagePA5Off.visible := false ;
          end
        else
          begin
            ImagePA5On.visible :=  false;
            ImagePA5Off.visible:=  true ;
          end ;
      if (PAledstatus AND $40) <> 0
        then
          begin
            ImagePA6On.visible  := true ;
            ImagePA6Off.visible := false ;
          end
        else
          begin
            ImagePA6On.visible :=  false;
            ImagePA6Off.visible:=  true ;
          end ;
      if (PAledstatus AND $80) <> 0
        then
          begin
            ImagePA7On.visible  := true ;
            ImagePA7Off.visible := false ;
          end
        else
          begin
            ImagePA7On.visible :=  false;
            ImagePA7Off.visible:=  true ;
          end ;
    end ;
end ;


procedure ShowPBleds(PBledstatus : integer) ;

begin
  with fSYM1SIM do
    begin
      if (PBledstatus AND $01) <> 0
        then
          begin
            ImagePB0On.visible  := true ;
            ImagePB0Off.visible := false ;
          end
        else
          begin
            ImagePB0On.visible :=  false;
            ImagePB0Off.visible:=  true ;
          end ;
      if (PBledstatus AND $02) <> 0
        then
          begin
            ImagePB1On.visible  := true ;
            ImagePB1Off.visible := false ;
          end
        else
          begin
            ImagePB1On.visible :=  false;
            ImagePB1Off.visible:=  true ;
          end ;
      if (PBledstatus AND $04) <> 0
        then
          begin
            ImagePB2On.visible  := true ;
            ImagePB2Off.visible := false ;
          end
        else
          begin
            ImagePB2On.visible :=  false;
            ImagePB2Off.visible:=  true ;
          end ;
      if (PBledstatus AND $08) <> 0
        then
          begin
            ImagePB3On.visible  := true ;
            ImagePB3Off.visible := false ;
          end
        else
          begin
            ImagePB3On.visible :=  false;
            ImagePB3Off.visible:=  true ;
          end ;
      if (PBledstatus AND $10) <> 0
        then
          begin
            ImagePB4On.visible  := true ;
            ImagePB4Off.visible := false ;
          end
        else
          begin
            ImagePB4On.visible :=  false;
            ImagePB4Off.visible:=  true ;
          end ;
      if (PBledstatus AND $20) <> 0
        then
          begin
            ImagePB5On.visible  := true ;
            ImagePB5Off.visible := false ;
          end
        else
          begin
            ImagePB5On.visible :=  false;
            ImagePB5Off.visible:=  true ;
          end ;
      if (PBledstatus AND $40) <> 0
        then
          begin
            ImagePB6On.visible  := true ;
            ImagePB6Off.visible := false ;
          end
        else
          begin
            ImagePB6On.visible :=  false;
            ImagePB6Off.visible:=  true ;
          end ;
      if (PBledstatus AND $80) <> 0
        then
          begin
            ImagePB7On.visible  := true ;
            ImagePB7Off.visible := false ;
          end
        else
          begin
            ImagePB7On.visible :=  false;
            ImagePB7Off.visible:=  true ;
          end ;
    end ;
end ;

function GetPAswitches : integer ;
var
  stat : integer ;

begin
  with fSYM1SIM do
    begin
      stat := 0 ;
      if ImagePA0SwOn.visible
        then
          stat := stat + $01 ;
      if ImagePA1SwOn.visible
        then
          stat := stat + $02 ;
      if ImagePA2SwOn.visible
        then
          stat := stat + $04 ;
      if ImagePA3SwOn.visible
        then
          stat := stat + $08 ;
      if ImagePA4SwOn.visible
        then
          stat := stat + $10 ;
      if ImagePA5SwOn.visible
        then
          stat := stat + $20 ;
      if ImagePA6SwOn.visible
        then
          stat := stat + $40 ;
      if ImagePA7SwOn.visible
        then
          stat := stat + $80 ;
    end ;
   GetPAswitches := stat ;
end ;

function GetPBswitches : integer ;

var
  stat : integer ;

begin
  with fSYM1SIM do
    begin
      stat := 0 ;
      if ImagePB0SwOn.visible
        then
          stat := stat + $01 ;
      if ImagePB1SwOn.visible
        then
          stat := stat + $02 ;
      if ImagePB2SwOn.visible
        then
          stat := stat + $04 ;
      if ImagePB3SwOn.visible
        then
          stat := stat + $08 ;
      if ImagePB4SwOn.visible
        then
          stat := stat + $10 ;
      if ImagePB5SwOn.visible
        then
          stat := stat + $20 ;
      if ImagePB6SwOn.visible
        then
          stat := stat + $40 ;
      if ImagePB7SwOn.visible
        then
          stat := stat + $80 ;
    end ;
  GetPBswitches := stat ;
end;

procedure PAPABledswitchesOff ;

begin
  with fSYM1SIM do
    begin
      ImagePA0SwOff.visible := true ;
      ImagePA1SwOff.visible := true ;
      ImagePA2SwOff.visible := true ;
      ImagePA3SwOff.visible := true ;
      ImagePA4SwOff.visible := true ;
      ImagePA5SwOff.visible := true ;
      ImagePA6SwOff.visible := true ;
      ImagePA7SwOff.visible := true ;
      ImagePA0SwOn.visible := false ;
      ImagePA1SwOn.visible := false ;
      ImagePA2SwOn.visible := false ;
      ImagePA3SwOn.visible := false ;
      ImagePA4SwOn.visible := false ;
      ImagePA5SwOn.visible := false ;
      ImagePA6SwOn.visible := false ;
      ImagePA7SwOn.visible := false ;
      ImagePA0off.visible := true ;
      ImagePA1off.visible := true ;
      ImagePA2off.visible := true ;
      ImagePA3off.visible := true ;
      ImagePA4off.visible := true ;
      ImagePA5off.visible := true ;
      ImagePA6off.visible := true ;
      ImagePA7off.visible := true ;
      ImagePA0on.visible := false ;
      ImagePA1on.visible := false ;
      ImagePA2on.visible := false ;
      ImagePA3on.visible := false ;
      ImagePA4on.visible := false ;
      ImagePA5on.visible := false ;
      ImagePA6on.visible := false ;
      ImagePA7on.visible := false ;
      ImagePB0SwOff.visible := true ;
      ImagePB1SwOff.visible := true ;
      ImagePB2SwOff.visible := true ;
      ImagePB3SwOff.visible := true ;
      ImagePB4SwOff.visible := true ;
      ImagePB5SwOff.visible := true ;
      ImagePB6SwOff.visible := true ;
      ImagePB7SwOff.visible := true ;
      ImagePB0SwOn.visible := false ;
      ImagePB1SwOn.visible := false ;
      ImagePB2SwOn.visible := false ;
      ImagePB3SwOn.visible := false ;
      ImagePB4SwOn.visible := false ;
      ImagePB5SwOn.visible := false ;
      ImagePB6SwOn.visible := false ;
      ImagePB7SwOn.visible := false ;
      ImagePB0off.visible := true ;
      ImagePB1off.visible := true ;
      ImagePB2off.visible := true ;
      ImagePB3off.visible := true ;
      ImagePB4off.visible := true ;
      ImagePB5off.visible := true ;
      ImagePB6off.visible := true ;
      ImagePB7off.visible := true ;
      ImagePB0on.visible := false ;
      ImagePB1on.visible := false ;
      ImagePB2on.visible := false ;
      ImagePB3on.visible := false ;
      ImagePB4on.visible := false ;
      ImagePB5on.visible := false ;
      ImagePB6on.visible := false ;
      ImagePB7on.visible := false ;

   end ;

 end ;

procedure ShowLED(lednumber : integer; segments : integer) ;
var
  pattern : Tleds ;

begin
  { convert segments ( bit 0-7 to pattern array 1..7 of boolean }
  pattern[1] := (segments and $01 <> 0) ;
  pattern[2] := (segments and $02 <> 0) ;
  pattern[3] := (segments and $04 <> 0) ;
  pattern[4] := (segments and $08 <> 0) ;
  pattern[5] := (segments and $10 <> 0) ;
  pattern[6] := (segments and $20 <> 0) ;
  pattern[7] := (segments and $40 <> 0) ;

  Led0toF(lednumber,pattern) ;


end;

procedure LED0toF(lednumber : integer; pattern : Tleds) ;
begin

with fSYM1SIM do
  case lednumber of
    1: begin
         led1a.visible := pattern[1] ;
         led1b.visible := pattern[2] ;
         led1c.visible := pattern[3] ;
         led1d.visible := pattern[4] ;
         led1e.visible := pattern[5] ;
         led1f.visible := pattern[6] ;
         led1g.visible := pattern[7] ;
       end ;
    2: begin
         led2a.visible := pattern[1] ;
         led2b.visible := pattern[2] ;
         led2c.visible := pattern[3] ;
         led2d.visible := pattern[4] ;
         led2e.visible := pattern[5] ;
         led2f.visible := pattern[6] ;
         led2g.visible := pattern[7] ;
       end ;
    3: begin
         led3a.visible := pattern[1] ;
         led3b.visible := pattern[2] ;
         led3c.visible := pattern[3] ;
         led3d.visible := pattern[4] ;
         led3e.visible := pattern[5] ;
         led3f.visible := pattern[6] ;
         led3g.visible := pattern[7] ;
        end ;
     4: begin
          led4a.visible := pattern[1] ;
          led4b.visible := pattern[2] ;
          led4c.visible := pattern[3] ;
          led4d.visible := pattern[4] ;
          led4e.visible := pattern[5] ;
          led4f.visible := pattern[6] ;
          led4g.visible := pattern[7] ;
        end ;
     5: begin
          led5a.visible := pattern[1] ;
          led5b.visible := pattern[2] ;
          led5c.visible := pattern[3] ;
          led5d.visible := pattern[4] ;
          led5e.visible := pattern[5] ;
          led5f.visible := pattern[6] ;
          led5g.visible := pattern[7] ;
        end ;
     6: begin
          led6a.visible := pattern[1] ;
          led6b.visible := pattern[2] ;
          led6c.visible := pattern[3] ;
          led6d.visible := pattern[4] ;
          led6e.visible := pattern[5] ;
          led6f.visible := pattern[6] ;
          led6g.visible := pattern[7] ;
        end ;
     end ;

end ;

procedure ShowLEDoff(lednumber : integer) ;

var
  leds : Tleds ;

begin
  leds[1] := false ;
  leds[2] := false ;
  leds[3] := false ;
  leds[4] := false ;
  leds[5] := false ;
  leds[6] := false ;
  leds[7] := false ;
  LED0toF(lednumber, leds) ;
end;

procedure ShowDecimalPoint(lednumber : integer; OnOff : boolean) ;
begin
  with fSYM1SIM do
    case lednumber of
      1 : ldp1.visible := OnOff ;
      2 : ldp2.visible := OnOff ;
      3 : ldp3.visible := OnOff ;
      4 : ldp4.visible := OnOff ;
      5 : ldp5.visible := OnOff ;
      6 : ldp6.visible := OnOff ;
    end;
end;

{ ---- keypad ---- }

const
  KeypadBorder = 10 ;

function KeyRect(row, column : integer) : TRect ;

var
  w, h : integer ;

begin
  w := (fSYM1SIM.Keypad.Width  - 2 * KeypadBorder) div 4 ;
  h := (fSYM1SIM.Keypad.Height - 2 * KeypadBorder) div 7 ;
  Result := Rect(KeypadBorder + column * w + 4, KeypadBorder + row * h + 4,
                 KeypadBorder + (column + 1) * w - 4,
                 KeypadBorder + (row + 1) * h - 4) ;
end;

procedure TfSYM1SIM.KeypadPaint(Sender: TObject);

const
  SYMorange = TColor($2D6FE8) ;
  SYMwhite  = TColor($EEF4F6) ;

var
  row, column,
  split         : integer ;
  r             : TRect ;
  face, ink     : TColor ;

  procedure CenterText(const s : string; y1, y2, size : integer;
                       ink : TColor) ;
  begin
    with Keypad.Canvas do
      begin
        Font.Color  := ink ;
        Font.Height := -size ;
        Font.Style  := [fsBold] ;
        TextOut((r.Left + r.Right - TextWidth(s)) div 2,
                (y1 + y2 - TextHeight(s)) div 2, s) ;
      end;
  end;

begin
  with Keypad.Canvas do
    begin
      Pen.Color := clBlack ;
      Brush.Style := bsSolid ;
      Brush.Color := SYMorange ;
      Rectangle(0, 0, Keypad.Width, Keypad.Height) ;
      for row := 0 to 6 do
        for column := 0 to 3 do
          with SYMkeys[row, column] do
            begin
              r := KeyRect(row, column) ;
              face := SYMwhite ;
              ink  := TColor($303030) ;
              if kind = kkShift
                then
                  begin
                    face := SYMorange ;
                    ink  := clWhite ;
                  end;
              if code = KeyDrawn
                then
                  face := TColor($A0C8D8) ;
              Pen.Color   := clWhite ;
              Brush.Style := bsSolid ;
              Brush.Color := face ;
              RoundRect(r.Left, r.Top, r.Right, r.Bottom, 8, 8) ;
              Brush.Style := bsClear ;
              split := r.Top + (r.Bottom - r.Top) * 2 div 5 ;
              if upper = ''
                then
                  CenterText(lower, r.Top, r.Bottom, 15, ink)
              else if kind = kkReset
                then
                  begin
                    CenterText(upper, r.Top, split + 4, 12, ink) ;
                    CenterText(lower, split, r.Bottom, 15, ink) ;
                  end
              else
                begin
                  { shifted function in white on orange }
                  Brush.Style := bsSolid ;
                  Brush.Color := SYMorange ;
                  FillRect(r.Left + 3, r.Top + 3, r.Right - 3, split) ;
                  Brush.Style := bsClear ;
                  CenterText(upper, r.Top + 3, split, 13, clWhite) ;
                  if kind = kkHex
                    then
                      CenterText(lower, split, r.Bottom, 22, ink)
                    else
                      CenterText(lower, split, r.Bottom, 17, ink) ;
                end;
            end;
    end;
end;

procedure TfSYM1SIM.KeypadMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  row, column : integer ;
begin
  if Button <> mbLeft
    then
      exit ;
  for row := 0 to 6 do
    for column := 0 to 3 do
      if Types.PtInRect(KeyRect(row, column), Types.Point(X, Y))
        then
          begin
            KeyOfMouse := SYMkeys[row, column].code ;
            MouseOnKey := true ;
            PressKey(KeyOfMouse) ;
            KeyDrawn := KeyOfMouse ;
            Keypad.Invalidate ;
          end;
end;

procedure TfSYM1SIM.KeypadMouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  MouseOnKey := false ;
  KeyOfMouse := SYMnokey ;
  KeyDrawn := SYMnokey ;
  Keypad.Invalidate ;
end;

procedure TfSYM1SIM.FormKeyPress(Sender: TObject; var Key: char);

{
 0-9 A-F : hex keys
 Enter   : CR
 - +     : - and SHIFT -
 > <     : > and SHIFT >
 G       : GO
 R       : REG
 M       : MEM
 L       : LD 2
 T       : SAV 2
 S       : SHIFT
 Esc     : RST
}

begin
  case upcase(Key) of
    '0' .. '9' : PressKey(SYMkeyHex[ord(Key) - ord('0')]) ;
    'A' .. 'F' : PressKey(SYMkeyHex[ord(upcase(Key)) - ord('A') + 10]) ;
    #13        : PressKey(SYMkeyCR) ;
    '-'        : PressKey(SYMkeyMINUS) ;
    '+'        : begin
                   PressKey(SYMkeySHIFT) ;
                   PressKey(SYMkeyMINUS) ;
                 end;
    '>'        : PressKey(SYMkeyARROW) ;
    '<'        : begin
                   PressKey(SYMkeySHIFT) ;
                   PressKey(SYMkeyARROW) ;
                 end;
    'G'        : PressKey(SYMkeyGO) ;
    'R'        : PressKey(SYMkeyREG) ;
    'M'        : PressKey(SYMkeyMEM) ;
    'L'        : PressKey(SYMkeyLD2) ;
    'T'        : PressKey(SYMkeySAV2) ;
    'S'        : PressKey(SYMkeySHIFT) ;
    #27        : PressKey(SYMkeyRST) ;
  end;
end;

procedure TfSYM1SIM.LogoPaint(Sender: TObject);
begin
  with Logo.Canvas do
    begin
      Pen.Color := clBlack ;
      Brush.Style := bsSolid ;
      Brush.Color := TColor($2E5A38) ;
      RoundRect(0, 0, Logo.Width, Logo.Height, 12, 12) ;
      Brush.Style := bsClear ;
      Font.Color  := clWhite ;
      Font.Style  := [fsBold] ;
      Font.Height := -48 ;
      TextOut((Logo.Width - TextWidth('SYM-1')) div 2, 18, 'SYM-1') ;
      Font.Height := -16 ;
      TextOut((Logo.Width - TextWidth('Synertek Systems 1978')) div 2, 88,
              'Synertek Systems 1978') ;
    end;
end;

procedure TfSYM1SIM.RefreshBoard;

{ show display, keypad and output pins, only what has been changed }

var
  cnt, key, pins : integer ;

begin
  for cnt := 0 to 5 do
    if Digits[cnt] <> LastDigits[cnt]
      then
        begin
          LastDigits[cnt] := Digits[cnt] ;
          ShowLED(cnt + 1, Digits[cnt]) ;
          ShowDecimalPoint(cnt + 1, (Digits[cnt] and $80) <> 0) ;
        end;
  ReadDisplay ;
  pins := VIA1.OutA ;
  if pins <> LastPA
    then
      begin
        LastPA := pins ;
        ShowPAleds(pins) ;
      end;
  pins := VIA1.OutB ;
  if pins <> LastPB
    then
      begin
        LastPB := pins ;
        ShowPBleds(pins) ;
      end;
  key := ActiveKey ;
  if key = SYMnokey
    then
      key := KeyOfMouse ;
  if key <> KeyDrawn
    then
      begin
        KeyDrawn := key ;
        Keypad.Invalidate ;
      end;
end;

{ ---- form ---- }

procedure TfSYM1SIM.FormClose(Sender: TObject;
  var CloseAction: TCloseAction);
begin
  CloseAction := caFree ;
  stoprun := true ;
  stoprunkey := true ;
end;

procedure TfSYM1SIM.FormCreate(Sender: TObject);
var
  cnt : integer ;
begin
  LoadSimulatorConfig ;
  SetCurrentDir(GetDefaultDirectory) ;
  ApplySerialPortConfig;
  borderIcons := [biSystemMenu,biMaximize] ;
  KeyDrawn := SYMnokey ;
  KeyOfMouse := SYMnokey ;
  TTY_on := false ;
  first_run_TTY := true ;
  SerialOut := false ;
  loadtextopen := false ;
  savetextopen := false ;
  PAPABledswitchesOff ;
  for cnt := 1 to 6 do
    begin
      ShowLEDoff(cnt) ;
      LastDigits[cnt - 1] := 0 ;
    end;
  ResetSYM ;
  tty_switch_off.visible := true ;
  tty_switch_on.visible := false ;
  ResetKeypressed := false ;
  Irun.visible := true ;
  Istop.visible := false ;
  caption := version ;
  ApplySlowDownSetting ;
end;

procedure TfSYM1SIM.ApplySlowDownSetting;
begin
  SlowDown := GetSlowDown ;
end;

procedure TfSYM1SIM.ApplySerialPortConfig;
begin
  with SerialPort do
  begin
    Device      := GetSerialPort;
    BaudRate    := GetSerialBaudRate;
    DataBits    := GetSerialDataBits;
    StopBits    := GetSerialStopBits;
    Parity      := GetSerialParity;
    FlowControl := GetSerialFlowControl;
  end;
end;

procedure TfSYM1SIM.SaveSerialPortConfig;
begin
  with SerialPort do
  begin
    SetSerialPort(Device);
    SetSerialBaudRate(BaudRate);
    SetSerialDataBits(DataBits);
    SetSerialStopBits(StopBits);
    SetSerialParity(Parity);
    SetSerialFlowControl(FlowControl);
  end;
end;

procedure TfSYM1SIM.ImagePA0SwOffClick(Sender: TObject);
begin
  ImagePA0SwOff.visible := false ;
  ImagePA0SwOn.visible := true ;
end;

procedure TfSYM1SIM.ImagePA0SwOnClick(Sender: TObject);
begin
  ImagePA0SwOff.visible := true ;
  ImagePA0SwOn.visible := false  ;
end;

procedure TfSYM1SIM.ImagePA1SwOffClick(Sender: TObject);
begin
  ImagePA1SwOff.visible := false ;
  ImagePA1SwOn.visible := true ;
end;

procedure TfSYM1SIM.ImagePA1SwOnClick(Sender: TObject);
begin
  ImagePA1SwOff.visible := true ;
  ImagePA1SwOn.visible := false  ;
end;

procedure TfSYM1SIM.ImagePA2SwOffClick(Sender: TObject);
begin
  ImagePA2SwOff.visible := false ;
  ImagePA2SwOn.visible := true ;
end;

procedure TfSYM1SIM.ImagePA2SwOnClick(Sender: TObject);
begin
  ImagePA2SwOff.visible := true ;
  ImagePA2SwOn.visible := false  ;
end;

procedure TfSYM1SIM.ImagePA3SwOffClick(Sender: TObject);
begin
  ImagePA3SwOff.visible := false ;
  ImagePA3SwOn.visible := true ;
end;

procedure TfSYM1SIM.ImagePA3SwOnClick(Sender: TObject);
begin
  ImagePA3SwOff.visible := true ;
  ImagePA3SwOn.visible := false  ;
end;

procedure TfSYM1SIM.ImagePA4SwOffClick(Sender: TObject);
begin
  ImagePA4SwOff.visible := false ;
  ImagePA4SwOn.visible := true ;
end;

procedure TfSYM1SIM.ImagePA4SwOnClick(Sender: TObject);
begin
  ImagePA4SwOff.visible := true ;
  ImagePA4SwOn.visible := false
end;

procedure TfSYM1SIM.ImagePA5SwOffClick(Sender: TObject);
begin
  ImagePA5SwOff.visible := false ;
  ImagePA5SwOn.visible := true ;
end;

procedure TfSYM1SIM.ImagePA5SwOnClick(Sender: TObject);
begin
  ImagePA5SwOff.visible := true ;
  ImagePA5SwOn.visible := false  ;
end;

procedure TfSYM1SIM.ImagePA6SwOffClick(Sender: TObject);
begin
  ImagePA6SwOff.visible := false ;
  ImagePA6SwOn.visible := true ;
end;

procedure TfSYM1SIM.ImagePA6SwOnClick(Sender: TObject);
begin
  ImagePA6SwOff.visible := true ;
  ImagePA6SwOn.visible := false  ;
end;

procedure TfSYM1SIM.ImagePA7SwOffClick(Sender: TObject);
begin
  ImagePA7SwOff.visible := false ;
  ImagePA7SwOn.visible := true ;
end;

procedure TfSYM1SIM.ImagePA7SwOnClick(Sender: TObject);
begin
  ImagePA7SwOff.visible := true ;
  ImagePA7SwOn.visible := false  ;
end;

procedure TfSYM1SIM.ImagePB0SwOffClick(Sender: TObject);
begin
  ImagePB0SwOff.visible := false ;
  ImagePB0SwOn.visible := true ;
end;

procedure TfSYM1SIM.ImagePB0SwOnClick(Sender: TObject);
begin
  ImagePB0SwOff.visible := true ;
  ImagePB0SwOn.visible := false
end;

procedure TfSYM1SIM.ImagePB1SwOffClick(Sender: TObject);
begin
  ImagePB1SwOff.visible := false ;
  ImagePB1SwOn.visible := true
end;

procedure TfSYM1SIM.ImagePB1SwOnClick(Sender: TObject);
begin
  ImagePB1SwOff.visible := true ;
  ImagePB1SwOn.visible := false
end;

procedure TfSYM1SIM.ImagePB2SwOffClick(Sender: TObject);
begin
  ImagePB2SwOff.visible := false ;
  ImagePB2SwOn.visible := true ;
end;

procedure TfSYM1SIM.ImagePB2SwOnClick(Sender: TObject);
begin
  ImagePB2SwOff.visible := true ;
  ImagePB2SwOn.visible := false
end;

procedure TfSYM1SIM.ImagePB3SwOffClick(Sender: TObject);
begin
  ImagePB3SwOff.visible := false ;
  ImagePB3SwOn.visible := true ;
end;

procedure TfSYM1SIM.ImagePB3SwOnClick(Sender: TObject);
begin
  ImagePB3SwOff.visible := true ;
  ImagePB3SwOn.visible := false
end;

procedure TfSYM1SIM.ImagePB4SwOffClick(Sender: TObject);
begin
 ImagePB4SwOff.visible := false ;
 ImagePB4SwOn.visible := true ;
end;

procedure TfSYM1SIM.ImagePB4SwOnClick(Sender: TObject);
begin
  ImagePB4SwOff.visible := true ;
  ImagePB4SwOn.visible := false
end;

procedure TfSYM1SIM.ImagePB5SwOffClick(Sender: TObject);
begin
 ImagePB5SwOff.visible := false ;
 ImagePB5SwOn.visible := true ;
end;

procedure TfSYM1SIM.ImagePB5SwOnClick(Sender: TObject);
begin
  ImagePB5SwOff.visible := true ;
  ImagePB5SwOn.visible := false
end;

procedure TfSYM1SIM.ImagePB6SwOffClick(Sender: TObject);
begin
  ImagePB6SwOff.visible := false ;
  ImagePB6SwOn.visible := true ;
end;

procedure TfSYM1SIM.ImagePB6SwOnClick(Sender: TObject);
begin
  ImagePB6SwOff.visible := true ;
  ImagePB6SwOn.visible := false
end;

procedure TfSYM1SIM.ImagePB7SwOffClick(Sender: TObject);
begin
 ImagePB7SwOff.visible := false ;
 ImagePB7SwOn.visible := true ;
end;

procedure TfSYM1SIM.ImagePB7SwOnClick(Sender: TObject);
begin
  ImagePB7SwOff.visible := true ;
  ImagePB7SwOn.visible := false

end;

{ ---- run ---- }

procedure DoRun ;
var
  runcnt      : integer ;
  StartCycles : int64 ;
  StartTime,
  ToWait      : int64 ;

begin
  if not stoprunkey
    then
      exit ; { runs already }
  with fSYM1SIM do
    begin
      Irun.visible := false ;
      Istop.visible:= true ;
      stoprunkey := false ;
      Fdebugwindow.trun.visible := true ;
      StartCycles := CycleCount ;
      StartTime := GetTickCount64 ;
      while not stoprunkey do
        begin
          for runcnt := 1 to 1000 do
            begin
              Onestep ;
              if Resetkeypressed
                then
                  begin
                    Resetkeypressed := false ;
                    PressRST ;
                  end;
            end;
          if (CycleCount - LastRefresh) > RefreshTime
            then
              begin
                RefreshBoard ;
                LastRefresh := CycleCount ;
              end;
          if SlowDown
            then
              begin
                { 1 MHz, 1000 cycles in a millisecond }
                ToWait := (CycleCount - StartCycles) div 1000
                          - int64(GetTickCount64 - StartTime) ;
                if ToWait > 0
                  then
                    Sleep(ToWait)
                else if ToWait < -200
                  then
                    begin
                      { too far behind, do not try to catch up }
                      StartCycles := CycleCount ;
                      StartTime := GetTickCount64 ;
                    end;
              end
          else if Idle
            then
              { nothing to do but wait for a key, let the PC rest }
              Sleep(1) ;
          Application.ProcessMessages ;
        end;
      Irun.visible := true ;
      Istop.visible:= false ;
      Fdebugwindow.trun.visible := false ;
    end ;
end;

procedure TfSYM1SIM.IrunClick(Sender: TObject);
begin
 DoRun ;
end;

procedure TfSYM1SIM.istopClick(Sender: TObject);
begin
  Irun.visible := true ;
  Istop.visible:= false ;
  stoprunkey := true ;
end;

{ ---- cassette ---- }

procedure TfSYM1SIM.MCassetteClick(Sender: TObject);
begin
  MTapeStatus.Caption := 'Tape at ' + IntToStr(Cassette.PositionSeconds) +
                         ' of ' + IntToStr(Cassette.LengthSeconds) +
                         ' seconds' ;
end;

procedure TfSYM1SIM.MTapeRewindClick(Sender: TObject);
begin
  Cassette.Rewind ;
end;

procedure TfSYM1SIM.MTapeNewClick(Sender: TObject);
begin
  if Cassette.Modified
    then
      if MessageDlg('The tape has not been saved. Insert a new tape?',
                    mtConfirmation, [mbYes, mbNo], 0) <> mrYes
        then
          exit ;
  Cassette.NewTape ;
end;

procedure TfSYM1SIM.MTapeLoadClick(Sender: TObject);
begin
  if DialogTapeLoad.Execute
    then
      try
        Cassette.LoadWav(DialogTapeLoad.FileName) ;
      except
        on E: Exception do
          ShowMessage('Error loading ' + DialogTapeLoad.FileName + ' ' +
                      E.Message) ;
      end;
end;

procedure TfSYM1SIM.MTapeSaveClick(Sender: TObject);
begin
  if DialogTapeSave.Execute
    then
      try
        Cassette.SaveWav(DialogTapeSave.FileName) ;
      except
        on E: Exception do
          ShowMessage('Error saving ' + DialogTapeSave.FileName + ' ' +
                      E.Message) ;
      end;
end;

{ ---- menus ---- }

const
  SYM1page = 'http://retro.hansotten.nl/6502-sbc/synertek-sym-ktm/sym-1/' ;

procedure TfSYM1SIM.MCheckforUpdateClick(Sender: TObject);
begin
  OpenURL(SYM1page) ;
end;

procedure TfSYM1SIM.mHelpfileClick(Sender: TObject);
begin
  OpenURL(SYM1page) ;
end;

procedure TfSYM1SIM.MSYM1manualClick(Sender: TObject);
begin
  OpenURL(SYM1page) ;
end;

procedure TfSYM1SIM.MDebuggerClick(Sender: TObject);
begin
  Fdebugwindow.visible := true ;
  Fdebugwindow.BringToFront ;
end;

procedure TfSYM1SIM.MdefaultworkdirectoryClick(Sender: TObject);
begin
  if SelectDefaultDirectoryDialog.execute
    then
      begin
        ShowMessage('Default work folder set to '
                    + SelectDefaultDirectoryDialog.filename) ;
        SetCurrentDir( SelectDefaultDirectoryDialog.filename) ;
        SetDefaultDirectory( SelectDefaultDirectoryDialog.filename) ;
      end ;
end;

procedure TfSYM1SIM.menuAboutClick(Sender: TObject);
begin
      ShowMessage(version)
end;


procedure TfSYM1SIM.MExitClick(Sender: TObject);
begin
  stoprunkey := true ;
  stoprun := true ;
  Close ;
end;
procedure TfSYM1SIM.MdebugClick(Sender: TObject);
begin
  Fdebugwindow.visible := true ;
  Fdebugwindow.BringToFront ;
end;

procedure TfSYM1SIM.MFileLoadClick(Sender: TObject);
begin
  FFileLoad.visible := true ;
  FFileLoad.BringToFront ;
end;

procedure TfSYM1SIM.MFileSaveClick(Sender: TObject);
begin
  FFileSave.visible := true ;
  FFileSave.BringToFront ;
end;

procedure TfSYM1SIM.mloadtextClick(Sender: TObject);
begin
  if LoadTextOpen
    then
      CloseFile(LoadTextfile) ;
  if DialogOpenTextfile.execute
    then
      begin
        LoadTextFilename := DialogOpenTextfile.filename ;
        try
          assignfile(LoadTextfile,LoadTextFilename) ;
        except
         on E: EInOutError do
           begin
             ShowMessage('Error opening '
                         + LoadTextFilename + ' '
                         + ' ' + E.Message);
             exit ;
           end
        end;
        reset(LoadTextfile) ;
        LoadTextOpen := true ;
        CRfound := false ;
        KeyAvailable := true ;
      end ;
end;

procedure TfSYM1SIM.mprofilerClick(Sender: TObject);
begin
  Fprofiler.visible := true ;
  Fprofiler.setfocus ;
  windowstate := wsNormal ;
end;

procedure TfSYM1SIM.MResetClick(Sender: TObject);
begin
  ResetSYM ;
  ResetSimulator ;
  RefreshBoard ;
end;

procedure TfSYM1SIM.MRunClick(Sender: TObject);
begin
  DoRun ;
end;

procedure TfSYM1SIM.msavetextClick(Sender: TObject);
var
  boxstyle,
  reply : integer ;
  question : Pchar ;

begin
    if SaveTextOpen
    then
      CloseFile(SaveTextfile) ;

    if DialogSaveText.execute
      then
        begin
          SaveTextFilename := DialogSaveText.filename ;
          if fileExists(SaveTextFilename)
            then
              begin
                BoxStyle := MB_ICONQUESTION + MB_YESNO;
                question := Pchar('Overwrite existing file ' +
                             SaveTextFilename + ' ?') ;
                Reply := Application.MessageBox(question, 'File exists',BoxStyle);
                if reply <> IDYES
                  then
                    exit
              end ;

          try
            assignfile(SaveTextfile,SaveTextFilename) ;
          except
           on E: EInOutError do
             begin
               ShowMessage('Error opening '
                           + SaveTextFilename + ' '
                           + ' ' + E.Message);
               exit ;
             end
          end;
          rewrite(SaveTextfile) ;
          SaveTextOpen := true ;
        end ;
 end;

procedure TfSYM1SIM.mSettingsClick(Sender: TObject);
begin
  fsettings.visible := true ;
  fsettings.setfocus ;
end;

procedure TfSYM1SIM.MStopClick(Sender: TObject);
begin
  Irun.visible := true ;
  Istop.visible:= false ;
  stoprunkey := true ;
end;

procedure TfSYM1SIM.mstopsavetextClick(Sender: TObject);
begin
  if SaveTextOpen
    then
      begin
        closefile(Savetextfile) ;
        SaveTextOpen := false ;
      end;
end;

procedure TfSYM1SIM.MTTYConsoleOffClick(Sender: TObject);
begin
    SwitchTTYoff ;
end;

procedure TfSYM1SIM.mTTYConsoleOnClick(Sender: TObject);
begin
  SwitchTTYon
end;

procedure TfSYM1SIM.mwconsoleClick(Sender: TObject);
begin
  Fconsole.visible := true ;
  Fconsole.setfocus ;
  WindowState := wsNormal ;
end;

procedure TfSYM1SIM.MwdebuggerClick(Sender: TObject);
begin
  Fdebugwindow.visible := true ;
  Fdebugwindow.setfocus ;
  WindowState := wsNormal ;
end;

procedure TfSYM1SIM.mwfileloadClick(Sender: TObject);
begin
  ffileload.visible := true ;
  ffileload.setfocus ;
  WindowState := wsNormal ;
end;

procedure TfSYM1SIM.mwfilesaveClick(Sender: TObject);
begin
  ffilesave.visible := true ;
  ffilesave.setfocus ;
  WindowState := wsNormal ;
end;

procedure TfSYM1SIM.MWsettingsClick(Sender: TObject);
begin
  fsettings.visible := true ;
  fsettings.setfocus ;
  WindowState := wsNormal ;
end;


procedure TfSYM1SIM.MwsymboltableClick(Sender: TObject);
begin
  Fsymboltable.visible := true ;
  Fsymboltable.setfocus ;
  WindowState := wsNormal ;
end;

procedure TfSYM1SIM.MwwatchClick(Sender: TObject);
begin
  FwatchBreak.visible := true ;
  FwatchBreak.setfocus ;
  WindowState := wsNormal ;
end;

procedure TfSYM1SIM.SerialPortRxData(Sender: TObject);
var
  str : string ;
begin
  str := SerialPort.ReadData ;
  lastkey := str[1] ;
  KeyAvailable := true ;
  if lastkey = chr(3)
    then
      VT_Break := true ;
end;

{ ---- terminal or keypad ---- }

procedure TfSYM1SIM.TTY_switch_offClick(Sender: TObject);
begin
  SwitchTTYon ;
end;

procedure TfSYM1SIM.TTY_switch_onClick(Sender: TObject);
begin
  SwitchTTYoff ;
end;

procedure SwitchTTYon ;

{ The monitor chooses between keypad and terminal after a reset.
  RAM is not changed by the reset, only the system RAM }

begin
  if not TTY_on
    then
      begin
        TTY_on := true ;
        ResetKeyPressed := true ;
        fSYM1SIM.tty_switch_on.visible  := true ;
        fSYM1SIM.tty_switch_off.visible := false ;
        if first_run_TTY
          then
            begin
              first_run_TTY := false ;
              Reset_VT ;
            end;
      end;
  if not SerialOut
    then
      begin
        Fconsole.visible := true ;
        FConsole.BringToFront ;
        FConsole.SetFocus ;
      end;
end ;

procedure SwitchTTYoff ;
begin
  if TTY_on
    then
      begin
        TTY_on:= false ;
        ResetKeyPressed := true ;
        fSYM1SIM.tty_switch_on.visible  := false ;
        fSYM1SIM.tty_switch_off.visible := true ;
      end
end ;

end.
