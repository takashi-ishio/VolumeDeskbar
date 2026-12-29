library VolumeDeskbar;

{$R 'resource.res' 'resource.rc'}

uses
  SysUtils,
  ComServ,
  Classes,
  DelphiBandForm in 'DelphiBandForm.pas' {VolumeBandForm},
  _DelphiBand in '_DelphiBand.pas',
  DelphiBand_TLB in 'DelphiBand_TLB.pas',
  Mixers in 'Mixers.pas',
  DeskbarConfig in 'DeskbarConfig.pas',
  frmConfig in 'frmConfig.pas' {ConfigDialog},
  TextResource in 'TextResource.pas',
  SHDocVw_TLB in 'SHDocVw_TLB.pas',
  Hook in 'Hook.pas',
  Hotkey in 'Hotkey.pas',
  MMDeviceApi in 'MMDeviceApi.pas',
  SoundVolume in 'SoundVolume.pas',
  OSVersion in 'OSVersion.pas';

exports
  DllGetClassObject,
  DllCanUnloadNow,
  DllRegisterServer,
  DllUnregisterServer;



{$R *.res}

begin
end.
 