unit usettings;

{
  Settings of the SYM-1 simulator

  MIT License

  Copyright (c) 2026 Hans Otten

  Work folder, console colors, serial port and speed are stored by uconfig,
  shared with the KIM-1 simulator. The ROMs in the sockets are only SYM-1.
}

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls,
  ExtCtrls, inifiles ;

type

  { Tfsettings }

  Tfsettings = class(TForm)
    Bsetdefaultworkingdir: TButton;
    bexit: TButton;
    bsetupserialport: TButton;
    BUseSerialPort: TButton;
    bEditColors: TButton;
    cbSlowDown: TCheckBox;
    cbBasic: TCheckBox;
    cbRae: TCheckBox;
    gbRoms: TGroupBox;
    rgColors: TRadioGroup;
    rgMonitor: TRadioGroup;
    SelectDefaultDirectoryDialog: TSelectDirectoryDialog;
    procedure bEditColorsClick(Sender: TObject);
    procedure bexitClick(Sender: TObject);
    procedure BsetdefaultworkingdirClick(Sender: TObject);
    procedure bsetupserialportClick(Sender: TObject);
    procedure BUseSerialPortClick(Sender: TObject);
    procedure cbRomChange(Sender: TObject);
    procedure cbSlowDownChange(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure rgColorsClick(Sender: TObject);
  private
    IsLoading : boolean ;
    procedure ApplyColors ;
  end;

var
  fsettings: Tfsettings;

procedure LoadSYMConfig ;

implementation

{$R *.lfm}

uses
  uconsole, uconfig, usym1, umainsym1sim ;

procedure LoadSYMConfig ;
var
  Ini : TIniFile ;
begin
  Ini := TIniFile.Create(GetAppConfigFile(False)) ;
  try
    BasicInstalled := Ini.ReadBool('SYM1', 'Basic', true) ;
    RaeInstalled   := Ini.ReadBool('SYM1', 'Rae', true) ;
    MonitorVersion := Ini.ReadInteger('SYM1', 'Monitor', 11) ;
  finally
    Ini.Free ;
  end;
end;

{ Tfsettings }

procedure Tfsettings.FormCreate(Sender: TObject);
var
  scheme : TSchemeType ;
begin
  ShowInTaskBar := stAlways ;
  borderIcons := [biSystemMenu,biMaximize] ;
  IsLoading := true ;
  rgColors.Items.Clear ;
  for scheme := low(TSchemeType) to high(TSchemeType) do
    rgColors.Items.Add(GetSchemeName(scheme)) ;
  rgColors.ItemIndex := ord(GetActiveScheme) ;
  cbSlowDown.Checked := GetSlowDown ;
  cbBasic.Checked := BasicInstalled ;
  cbRae.Checked   := RaeInstalled ;
  if MonitorVersion = 10
    then
      rgMonitor.ItemIndex := 1
    else
      rgMonitor.ItemIndex := 0 ;
  IsLoading := false ;
  ApplyColors ;
end;

procedure Tfsettings.ApplyColors ;
begin
  SetConsoleConfig(GetSchemeFontColor(GetActiveScheme),
                   GetSchemeBkColor(GetActiveScheme)) ;
end;

procedure Tfsettings.rgColorsClick(Sender: TObject);
begin
  if IsLoading or (rgColors.ItemIndex < 0)
    then
      exit ;
  SetActiveScheme(TSchemeType(rgColors.ItemIndex)) ;
  ApplyColors ;
end;

procedure Tfsettings.bEditColorsClick(Sender: TObject);

{ change the colors of the chosen scheme }

var
  dialog : TColorDialog ;
  ink, paper : TColor ;
begin
  dialog := TColorDialog.Create(self) ;
  try
    ink   := GetSchemeFontColor(GetActiveScheme) ;
    paper := GetSchemeBkColor(GetActiveScheme) ;
    dialog.Title := 'Text color' ;
    dialog.Color := ink ;
    if dialog.Execute
      then
        ink := dialog.Color ;
    dialog.Title := 'Background color' ;
    dialog.Color := paper ;
    if dialog.Execute
      then
        paper := dialog.Color ;
    SetSchemeColors(GetActiveScheme, ink, paper) ;
    ApplyColors ;
  finally
    dialog.Free ;
  end;
end;

procedure Tfsettings.BsetdefaultworkingdirClick(Sender: TObject);
begin
  if SelectDefaultDirectoryDialog.execute
    then
      begin
        ShowMessage('Default work folder set to '
                    + SelectDefaultDirectoryDialog.filename) ;
        SetCurrentDir( SelectDefaultDirectoryDialog.filename) ;
        SetDefaultDirectory(SelectDefaultDirectoryDialog.filename) ;
      end ;
end ;

procedure Tfsettings.bsetupserialportClick(Sender: TObject);
begin
  fSYM1SIM.SerialPort.ShowSetupDialog ;
  fSYM1SIM.SaveSerialPortConfig ;
end;

procedure Tfsettings.BUseSerialPortClick(Sender: TObject);
begin
  if SerialOut
    then
      begin
        fSYM1SIM.SerialPort.Close ;
        SerialOut := false ;
        Fconsole.visible := true ;
        BUseSerialPort.caption := 'Use Serial Port'
      end
    else
      begin
        fSYM1SIM.SerialPort.Open ;
        SerialOut := true ;
        Fconsole.visible := false ;
        BUseSerialPort.caption := 'Use Console'
      end;
end;

procedure Tfsettings.cbSlowDownChange(Sender: TObject);
begin
  if IsLoading
    then
      exit ;
  SetSlowDown(cbSlowDown.Checked) ;
  fSYM1SIM.ApplySlowDownSetting ;
end;

procedure Tfsettings.cbRomChange(Sender: TObject);

{ used at the next Reset simulation, that also clears the memory }

var
  Ini : TIniFile ;
begin
  if IsLoading
    then
      exit ;
  ForceDirectories(GetAppConfigDir(False)) ;
  Ini := TIniFile.Create(GetAppConfigFile(False)) ;
  try
    Ini.WriteBool('SYM1', 'Basic', cbBasic.Checked) ;
    Ini.WriteBool('SYM1', 'Rae', cbRae.Checked) ;
    if rgMonitor.ItemIndex = 1
      then
        Ini.WriteInteger('SYM1', 'Monitor', 10)
      else
        Ini.WriteInteger('SYM1', 'Monitor', 11) ;
  finally
    Ini.Free ;
  end;
end;

procedure Tfsettings.bexitClick(Sender: TObject);
begin
  fsettings.visible := false ;
end;

end.
