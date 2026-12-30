program SYM1SIM;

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

{ SYM-1 Simulator change log

V0.1 December 2026 First version, based upon the KIM-1 and TIM/Jolt simulators
V0.1.1 December 2026 Photo of a SY VIM Model 1 on the form, also used for the keypad
V0.1.2 December 2026 Choice between SUPERMON 1.0 and 1.1 in the settings
V0.1.3 December 2026 Photo of the keypad aligned

  Shared with the KIM-1 and TIM/Jolt simulators. SYM1SIM, defined in the
  project options, selects the SYM-1 units in the uses clause:
    u6502cpu, uconsole, uconfig, udebugwindow, udisassemble6502, ufileload,
    ufilesave, loadhexformats, savehexformats, ufillmemory, uhexsearch,
    umovecopymemory, uprofiler, usymboltable, uwatchbreak
  Only for the SYM-1:
    usym1, umainsym1sim, usettings
  New and general:
    uvia6522, uriot6532, ucassette
}

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}
  cthreads,
  {$ENDIF}
  Interfaces, // this includes the LCL widgetset
  Forms, LazSerialPort,
  { you can add units after this }
  umainsym1sim, u6502cpu, uconsole, udebugwindow, udisassemble6502, usym1,
  uvia6522, uriot6532, ucassette,
  ufileload, ufilesave, savehexformats, loadhexformats, usymboltable,
  uwatchbreak, uprofiler, usettings, uconfig,
  uhexSearch, umovecopymemory, ufillmemory;

{$R *.res}

begin
  RequireDerivedFormResource:=True;
  Application.Scaled:=True;
  Application.Initialize;
  Application.CreateForm(TfSYM1SIM, fSYM1SIM);
  Application.CreateForm(TFconsole, Fconsole);
  Application.CreateForm(TFdebugwindow, Fdebugwindow);
  Application.CreateForm(Tffileload, ffileload);
  Application.CreateForm(Tffilesave, ffilesave);
  Application.CreateForm(TFsymboltable, Fsymboltable);
  Application.CreateForm(TFwatchBreak, FwatchBreak);
  Application.CreateForm(TFprofiler, Fprofiler);
  Application.CreateForm(Tfsettings, fsettings);
  Application.CreateForm(TFHexSearch, FHexSearch);
  Application.CreateForm(TFMoveCopyMemory, FMoveCopyMemory);
  Application.CreateForm(TFFillmemory, FFillmemory);
  Reset_VT;
  Application.Run;
end.
