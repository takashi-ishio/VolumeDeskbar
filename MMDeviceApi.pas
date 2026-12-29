unit MMDeviceApi;

{$MINENUMSIZE 4}
{$WEAKPACKAGEUNIT}

interface

uses Windows, ComObj, ActiveX;

const
  CLASS_IMMDeviceEnumerator: TGUID              = '{BCDE0395-E52F-467C-8E3D-C4579291692E}';
  IID_IMMDeviceEnumerator: TGUID                = '{A95664D2-9614-4F35-A746-DE8DB63617E6}';
  IID_IMMDevice: TGUID                          = '{D666063F-1587-4E43-81F1-B948E807363F}';
  IID_IMMDeviceCollection: TGUID                = '{0BD7A1BE-7A1A-44DB-8397-CC5392387B5E}';
  IID_IAudioEndpointVolume: TGUID               = '{5CDF2C82-841E-4546-9722-0CF74078229A}';
  IID_IAudioMeterInformation : TGUID            = '{C02216F6-8C67-4B5B-9D00-D008E73E0064}';
  IID_IAudioEndpointVolumeCallback: TGUID       = '{657804FA-D6AD-4496-8A60-352752AF4F89}';

type
  EDataFlow = (
    eRender	= 0,
    eCapture,
    eAll,
    EDataFlow_enum_count
  );

  ERole = (
    eConsole	= 0,
    eMultimedia,
    eCommunications,
    ERole_enum_count
  );

  PAUDIO_VOLUME_NOTIFICATION_DATA = ^AUDIO_VOLUME_NOTIFICATION_DATA;
  AUDIO_VOLUME_NOTIFICATION_DATA = packed record
    guidEventContext: TGUID;
    bMuted: BOOL;
    fMasterVolume: Single;
    nChannels: UINT;
    afChannelVolumes: array [1..1] of Single;
  end;


  IAudioEndpointVolumeCallback = interface(IUnknown)
    ['{657804FA-D6AD-4496-8A60-352752AF4F89}']
    function OnNotify(pNotify: PAUDIO_VOLUME_NOTIFICATION_DATA): HRESULT;
  end;


  IMMNotificationClient = interface(IUnknown)
  end;

  IPropertyStore = interface(IUnknown)
  end;


  IAudioEndpointVolume = interface(IUnknown)
    ['{5CDF2C82-841E-4546-9722-0CF74078229A}']
    function RegisterControlChangeNotify(pNotify: IAudioEndpointVolumeCallback): HRESULT; stdcall;
    function UnregisterControlChangeNotify(pNotify: IAudioEndpointVolumeCallback): HRESULT; stdcall;
    function GetChannelCount(var pnChannelCount: uint): HRESULT; stdcall;
    function SetMasterVolumeLevel(fLevelDB: Single; pguidEventContext: PGuid): HRESULT; stdcall;
    function SetMasterVolumeLevelScalar(fLevel: Single; pguidEventContext: PGuid): HRESULT; stdcall;
    function GetMasterVolumeLevel(var pfLevelDB: Single): HRESULT; stdcall;
    function GetMasterVolumeLevelScalar(var pfLevel: Single): HRESULT; stdcall;
    function SetChannelVolumeLevel(nChannel: uint; fLevelDB: Single; pguidEventContext: PGuid): HRESULT; stdcall;
    function SetChannelVolumeLevelScalar(nChannel: uint; fLevel: Single; pguidEventContext: PGuid): HRESULT; stdcall;
    function GetChannelVolumeLevel(nChannel: uint; fLevelDB: Single): HRESULT; stdcall;
    function GetChannelVolumeLevelScalar(nChannel: uint; fLevel: Single): HRESULT; stdcall;
    function SetMute(bMute: LongInt; pguidEventContext: PGuid): HRESULT; stdcall;
    function GetMute(var pbMute: bool): HRESULT; stdcall;
    function GetVolumeStepInfo(var pnStep: uint; var pnStepCount: uint): HRESULT; stdcall;
    function VolumeStepUp(pguidEventContext: PGuid): HRESULT; stdcall;
    function VolumeStepDown(pguidEventContext: PGuid): HRESULT; stdcall;
    function QueryHardwareSupport(var pdwHardwareSupportMask: uint): HRESULT; stdcall;
    function GetVolumeRange(var pflVolumeMindB: Single; var pflVolumeMaxdB: Single;
                            var pflVolumeIncrementdB: Single): HRESULT; stdcall;
  end;

type
  IMMDevice = interface(IUnknown)
    ['{D666063F-1587-4E43-81F1-B948E807363F}']
    function Activate(var iid: TGUID; dwClsCtx:uint; pActivationParams:PPropVariant; var ppInterface:IUnknown):HRESULT; stdcall;
    function OpenPropertyStore(stgmAccess:integer;var ppProperties:IPropertyStore):HRESULT; stdcall;
    function GetId(ppstrId:PWChar):HRESULT; stdcall;
    function GetState(var pdwState:Integer):HRESULT; stdcall;
  end;

type
  IMMDeviceCollection = interface(IUnknown)
    ['{0BD7A1BE-7A1A-44DB-8397-CC5392387B5E}']
    function GetCount(var pcDevices:uint):HRESULT; stdcall;
    function Item(nDevice: uint; var ppDevice:IMMDevice):HRESULT; stdcall;
  end;

type
  IMMDeviceEnumerator = interface(IUnknown)
    ['{A95664D2-9614-4F35-A746-DE8DB63617E6}']
    function EnumAudioEndpoints(dataFlow:EDataFlow; dwStateMask:DWORD; var ppDevices: IMMDeviceCollection):HRESULT; stdcall;
    function GetDefaultAudioEndpoint(dataFlow:EDataFlow; role:ERole; var ppEndpoint:IMMDevice):HRESULT; stdcall;
    function GetDevice(pwstrId: PWChar;var ppDevice:IMMDevice):HRESULT; stdcall;
    function RegisterEndpointNotificationCallback(var pClient:IMMNotificationClient):HRESULT; stdcall;
    function UnregisterEndpointNotificationCallback(var pClient:IMMNotificationClient):HRESULT; stdcall;
end;

implementation

end.
