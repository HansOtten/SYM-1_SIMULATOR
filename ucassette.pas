unit ucassette;

{
  Cassette recorder on the level of the audio signal

  MIT License

  Copyright (c) 2026 Hans Otten

  The tape is a list of times in microseconds (cycles at 1 MHz) between two
  changes of level. The program in the 6502 makes and reads the signal, so
  every format works: KIM, SYM high speed or a format of your own.

  There are no play and record buttons. The motor is controlled by the
  simulated computer. When it writes to the tape output the tape is recorded
  from the current position, when it reads the tape input the tape plays.
  Rewind before loading, like a real recorder.

  WAV files: written as 8 bit mono 44100 Hz, read as 8 or 16 bit PCM
}

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils ;

type

  { TCassette }

  TCassette = class
  private
    FEdges    : array of longint ;
    FCount    : integer ;
    FPosition : integer ;
    FLevel    : boolean ;
    FLastTime : int64 ;
    FRecording,
    FMotor    : boolean ;
    procedure AddEdge(time : int64) ;
  public
    Modified  : boolean ;
    procedure NewTape ;
    procedure Rewind ;
    procedure SetMotor(OnOff : boolean; now : int64) ;
    procedure WriteLevel(level : boolean; now : int64) ;
    function  ReadLevel(now : int64) : boolean ;
    procedure SaveWav(const filename : string) ;
    procedure LoadWav(const filename : string) ;
    function  LengthSeconds : integer ;
    function  PositionSeconds : integer ;
    property  Motor : boolean read FMotor ;
    property  Recording : boolean read FRecording ;
  end;

implementation

const
  WavRate = 44100 ;

type
  TWavHeader = packed record
    riff       : array[0..3] of char ;
    size       : longword ;
    wavefmt    : array[0..7] of char ;
    fmtsize    : longword ;
    format,
    channels   : word ;
    rate,
    byterate   : longword ;
    align,
    bits       : word ;
    data       : array[0..3] of char ;
    datasize   : longword ;
  end;

procedure TCassette.NewTape ;
begin
  FCount := 0 ;
  FPosition := 0 ;
  FLevel := false ;
  FRecording := false ;
  Modified := false ;
end;

procedure TCassette.Rewind ;
begin
  FPosition := 0 ;
  FLevel := false ;
  FRecording := false ;
end;

procedure TCassette.AddEdge(time : int64) ;
begin
  if time > 60000000
    then
      time := 60000000 ;
  if FPosition >= length(FEdges)
    then
      setlength(FEdges, length(FEdges) * 2 + 65536) ;
  FEdges[FPosition] := time ;
  inc(FPosition) ;
  FCount := FPosition ; { recording erases what was behind it }
  Modified := true ;
end;

procedure TCassette.SetMotor(OnOff : boolean; now : int64) ;
begin
  if OnOff and (not FMotor)
    then
      FLastTime := now ;
  if (not OnOff) and FMotor and FRecording
    then
      { close with half a second of silence }
      AddEdge(500000) ;
  if OnOff <> FMotor
    then
      FRecording := false ;
  FMotor := OnOff ;
end;

procedure TCassette.WriteLevel(level : boolean; now : int64) ;
begin
  if (not FMotor) or (level = FLevel)
    then
      exit ;
  FRecording := true ;
  AddEdge(now - FLastTime) ;
  FLastTime := now ;
  FLevel := level ;
end;

function TCassette.ReadLevel(now : int64) : boolean ;
begin
  if FMotor and (not FRecording)
    then
      while (FPosition < FCount) and (now - FLastTime >= FEdges[FPosition]) do
        begin
          FLastTime := FLastTime + FEdges[FPosition] ;
          inc(FPosition) ;
          FLevel := not FLevel ;
        end;
  ReadLevel := FLevel ;
end;

function TCassette.LengthSeconds : integer ;
var
  i     : integer ;
  total : int64 ;
begin
  total := 0 ;
  for i := 0 to FCount - 1 do
    total := total + FEdges[i] ;
  LengthSeconds := total div 1000000 ;
end;

function TCassette.PositionSeconds : integer ;
var
  i     : integer ;
  total : int64 ;
begin
  total := 0 ;
  for i := 0 to FPosition - 1 do
    total := total + FEdges[i] ;
  PositionSeconds := total div 1000000 ;
end;

procedure TCassette.SaveWav(const filename : string) ;
var
  header  : TWavHeader ;
  stream  : TMemoryStream ;
  i       : integer ;
  time,
  sample  : int64 ;
  value   : byte ;
begin
  stream := TMemoryStream.Create ;
  try
    stream.Write(header, sizeof(header)) ;
    time := 0 ;
    sample := 0 ;
    value := 64 ;
    for i := 0 to FCount - 1 do
      begin
        time := time + FEdges[i] ;
        while sample * 1000000 < time * WavRate do
          begin
            stream.WriteByte(value) ;
            inc(sample) ;
          end;
        value := 256 - value ;
      end;
    header.riff     := 'RIFF' ;
    header.size     := 36 + sample ;
    header.wavefmt  := 'WAVEfmt ' ;
    header.fmtsize  := 16 ;
    header.format   := 1 ;
    header.channels := 1 ;
    header.rate     := WavRate ;
    header.byterate := WavRate ;
    header.align    := 1 ;
    header.bits     := 8 ;
    header.data     := 'data' ;
    header.datasize := sample ;
    stream.Position := 0 ;
    stream.Write(header, sizeof(header)) ;
    stream.SaveToFile(filename) ;
    Modified := false ;
  finally
    stream.Free ;
  end;
end;

procedure TCassette.LoadWav(const filename : string) ;
var
  stream   : TMemoryStream ;
  id       : array[0..3] of char ;
  size     : longword ;
  next     : int64 ;
  format,
  channels,
  align,
  bits     : word ;
  rate     : longword ;
  frames,
  i        : int64 ;
  p        : pbyte ;
  value,
  peak,
  hyst     : integer ;
  level    : boolean ;
  time,
  last     : int64 ;

  function sample(n : int64) : integer ;
  begin
    if bits = 8
      then
        sample := (integer(p[n * align]) - 128) * 256
      else
        sample := smallint(p[n * align] or (p[n * align + 1] shl 8)) ;
  end;

begin
  stream := TMemoryStream.Create ;
  try
    stream.LoadFromFile(filename) ;
    id := '    ' ;
    size := 0 ;
    format := 0 ;
    channels := 0 ;
    rate := 0 ;
    align := 0 ;
    bits := 0 ;
    p := nil ;
    frames := 0 ;
    if stream.Size < sizeof(TWavHeader)
      then
        raise Exception.Create('Not a WAV file') ;
    stream.Read(id, 4) ;
    if id <> 'RIFF'
      then
        raise Exception.Create('Not a WAV file') ;
    stream.Position := 12 ;
    while stream.Position + 8 <= stream.Size do
      begin
        stream.Read(id, 4) ;
        stream.Read(size, 4) ;
        next := stream.Position + size + (size and 1) ;
        if id = 'fmt '
          then
            begin
              stream.Read(format, 2) ;
              stream.Read(channels, 2) ;
              stream.Read(rate, 4) ;
              stream.Position := stream.Position + 4 ;
              stream.Read(align, 2) ;
              stream.Read(bits, 2) ;
            end
        else if (id = 'data') and (align > 0)
          then
            begin
              if stream.Position + size > stream.Size
                then
                  size := stream.Size - stream.Position ;
              p := pbyte(stream.Memory) + stream.Position ;
              frames := size div align ;
              break ;
            end;
        stream.Position := next ;
      end;
    if (p = nil) or (format <> 1) or (rate = 0) or
       ((bits <> 8) and (bits <> 16))
      then
        raise Exception.Create('Only 8 or 16 bit PCM WAV files can be used') ;

    { zero crossings, with some hysteresis against noise }
    peak := 0 ;
    for i := 0 to frames - 1 do
      begin
        value := abs(sample(i)) ;
        if value > peak
          then
            peak := value ;
      end;
    hyst := peak div 10 ;
    NewTape ;
    level := false ;
    last := 0 ;
    for i := 0 to frames - 1 do
      begin
        value := sample(i) ;
        if (level and (value < -hyst)) or ((not level) and (value > hyst))
          then
            begin
              level := not level ;
              time := i * 1000000 div rate ;
              AddEdge(time - last) ;
              last := time ;
            end;
      end;
    { silence at the end }
    AddEdge(500000) ;
    Rewind ;
    Modified := false ;
  finally
    stream.Free ;
  end;
end;

end.
