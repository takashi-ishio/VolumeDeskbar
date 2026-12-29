program VolumeDeskbarTest;

{$R 'resource.res' 'resource.rc'}

uses
  Forms,
  VolumeDeskbarTestForm in 'VolumeDeskbarTestForm.pas' {Form1},
  DelphiBandForm in 'DelphiBandForm.pas' {BandForm},
  DeskbarConfig in 'DeskbarConfig.pas',
  Mixers in 'Mixers.pas',
  frmConfig in 'frmConfig.pas' {ConfigDialog},
  TextResource in 'TextResource.pas',
  RegWatch in 'RegWatch.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
