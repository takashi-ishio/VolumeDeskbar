unit SoundVolume;

interface

uses
  DeskbarConfig, Mixers, MMDeviceApi, Forms, Windows, Messages, Math,
  Dialogs, SysUtils, // for debug
  ActiveX, ComObj, Classes, MMSystem;

type
    TVolumeUpdateNotification = procedure of object;


    TSoundVolume = class
    private
        FConfig: TDeskbarConfig;

        constructor Create;
    public
        // getter
        function active: boolean; virtual; abstract;
        function getVolume: integer; virtual; abstract;
        function getMute: boolean; virtual; abstract;
        procedure getDeviceList(deviceList: TStrings); virtual; abstract;

        // status updater
        procedure ChangeMute; virtual; abstract;
        procedure setVolume(volume: Integer); virtual; abstract; // volume = 0..100
        procedure selectTargetDevice; virtual; abstract;
        procedure refresh; virtual; abstract;

        // properties set by outside
        property Config: TDeskbarConfig read FConfig write FConfig;
    end;


    // for Windows 98, 2000, XP
    TMixerWrapper = class(TSoundVolume)
    private
        mixer: TMixer;
        FMasterItem: TMixerItem;
        FWaveItem: TMixerItem;

        FOnUpdate: TVolumeUpdateNotification;

    public
        constructor Create(callback: THandle);
        destructor Destroy; override;

        function active: boolean; override;
        function getVolume: integer; override;
        function getMute: boolean; override;
        procedure getDeviceList(deviceList: TStrings); override;

        procedure ChangeMute; override;
        procedure setVolume(volume: Integer); override;
        procedure selectTargetDevice; override;
        procedure refresh; override;

        procedure OnMixerControlChange(Handle: HMixer; ID: Cardinal);
        property OnUpdate: TVolumeUpdateNotification read FOnUpdate write FOnUpdate;
    end;


    TAudioEndPointWrapper = class;

    TAudioEndPointListener = class(TInterfacedObject, IAudioEndpointVolumeCallback)
    public
        constructor Create;
        function OnNotify(pNotify: PAUDIO_VOLUME_NOTIFICATION_DATA): HRESULT;
    end;

    // for Windows Vista
    TAudioEndPointWrapper = class(TSoundVolume)
    private
        FActive: boolean;
        FEndPoint: IAudioEndpointVolume;
        FListener: IAudioEndpointVolumeCallback;
        FMemory: THandle;

        constructor Create(owner: TForm);

    public
        class function GetInstance(owner: TForm): TAudioEndPointWrapper;

        destructor Destroy; override;

        function active: boolean; override;
        function getVolume: integer; override;
        function getMute: boolean; override;
        procedure getDeviceList(deviceList: TStrings); override;

        procedure ChangeMute; override;
        procedure setVolume(volume: Integer); override;
        procedure selectTargetDevice; override;
        procedure refresh; override;

        procedure listen;
    end;


implementation

uses
    DelphiBandForm;

const
    AudioEndPoint_GUID: TGUID = '{A8777F51-C1D4-4633-BAA0-CAF62D3497F8}';
    BandOwnerMemory: string = 'VolumeDeskbar_BandOwner';


type
    TBANDOWNER = record
        form: THandle;
    end;
    PBANDOWNER = ^TBANDOWNER;


constructor TSoundVolume.Create;
begin
    FConfig := nil;
end;


procedure WriteFMObj(form: TForm);
var
    hMem: THandle;
    p: PBANDOWNER;
begin
    hMem := OpenFileMapping(FILE_MAP_ALL_ACCESS, False, PChar(BandOwnerMemory));
    if hMem = 0 then Exit;
    p := PBANDOWNER(MapViewOfFile(hMem, FILE_MAP_ALL_ACCESS, 0, 0, 0));
    if p = nil then begin
        CloseHandle(hMem);
        Exit;
    end;
    p.form := form.Handle;
    UnmapViewOfFile(p);
    CloseHandle(hMem);
end;

function ReadFMObj: THandle;
var
    hMem: THandle;
    p: PBANDOWNER;
begin
    hMem := OpenFileMapping(FILE_MAP_ALL_ACCESS, False, PChar(BandOwnerMemory));
    if hMem = 0 then begin
        Result := 0; //nil;
        Exit;
    end;
    p := PBANDOWNER(MapViewOfFile(hMem, FILE_MAP_ALL_ACCESS, 0, 0, 0));
    if p = nil then begin
        CloseHandle(hMem);
        Result := 0; //nil;
        Exit;
    end;
    Result := p.form;
    UnmapViewOfFile(p);
    CloseHandle(hMem);
end;

// "callback" is aForm.Handle.
// The form will recieve MM_MIXM_CONTROL_CHANGE message
// when the system sound volume is updated.
constructor TMixerWrapper.Create(callback: Cardinal);
begin
    inherited Create;
    mixer := TMixer.Create;
    mixer.CallbackWindow := callback;
    mixer.Scan;
end;


destructor TMixerWrapper.Destroy;
begin
    mixer.Clear;
    mixer.Free;
end;


procedure TMixerWrapper.getDeviceList(deviceList: TStrings);
var
    i: integer;
begin
    deviceList.Clear;
    for i:=0 to mixer.Count-1 do begin
        deviceList.add(mixer.Devs[i].Name);
    end;
end;


procedure TMixerWrapper.refresh;
begin
    FMasterItem := nil;
    FWaveItem := nil;
    mixer.Scan;
    selectTargetDevice;
end;


function TMixerWrapper.active: boolean;
begin
    Result := false;

    case Config.ControlTarget of
    CONTROL_TARGET_MASTER, CONTROL_TARGET_BOTH:
        Result := FMasterItem <> nil;

    CONTROL_TARGET_WAVE:
        Result := FWaveItem <> nil;

    end;
end;


function TMixerWrapper.getVolume: integer;
begin
    Result := 0;
    if Active then begin
        case Config.ControlTarget of
        CONTROL_TARGET_MASTER, CONTROL_TARGET_BOTH:
            Result := FMasterItem.Volume;

        CONTROL_TARGET_WAVE:
            Result := FWaveItem.Volume;
        end;
    end;
end;


function TMixerWrapper.getMute: boolean;
begin
    Result := false;
    if Active then begin
        case Config.ControlTarget of
        CONTROL_TARGET_MASTER, CONTROL_TARGET_BOTH:
            Result := FMasterItem.Mute;

        CONTROL_TARGET_WAVE:
            Result := FWaveItem.Mute;
        end;
    end;
end;


procedure TMixerWrapper.ChangeMute;
begin
    if Active then begin
        case Config.ControlTarget of
        CONTROL_TARGET_MASTER, CONTROL_TARGET_BOTH:
            FMasterItem.Mute := not FMasterItem.Mute;

        CONTROL_TARGET_WAVE:
            FWaveItem.Mute := not FWaveItem.Mute;
        end;
    end;
end;


procedure TMixerWrapper.setVolume(volume: Integer);
begin
    if Active then begin
        case Config.ControlTarget of
        CONTROL_TARGET_MASTER, CONTROL_TARGET_BOTH:
            FMasterItem.Volume := volume;

        CONTROL_TARGET_WAVE:
            FWaveItem.Volume := volume;

        end;
    end;
end;


procedure TMixerWrapper.selectTargetDevice;
var
    targetDevice : TMixerDev;
begin
    targetDevice := mixer.DevOfName(Fconfig.TargetDevice);
    if targetDevice = nil then targetDevice := mixer.PrimaryDevice;

    if targetDevice = nil then begin
        FMasterItem := nil;
        FWaveItem := nil;
    end else begin
        FMasterItem := targetDevice.ItemOfType(dtSpeakers);
        FWaveItem := targetDevice.ItemOfType(ltWaveOut);
    end;
end;


// "Callback" window must call this method
// when the window get MM_MIXM_CONTROL_CHANGE method with parameters:
//   aMixerWrapper.OnMixerControlChange(Message.wParam, Message.lParam);
procedure TMixerWrapper.OnMixerControlChange(Handle: HMixer; ID: Cardinal);

    function getItem: TMixerItem;
    var
        Dev: TMixerDev;
    begin
        Dev := mixer.DevOfHandle(Handle);
        if Dev <> nil then
            Result := Dev.ItemOfLineID(ID)
        else
            Result := nil;

    end;

begin
    if Config.ControlTarget = CONTROL_TARGET_BOTH then begin
        // syncrhonize two items; copy the modified values to the other one.
        if (FWaveItem <> nil) and (FMasterItem <> nil) then begin
            if (getItem = FWaveItem) then begin
               if FWaveItem.Volume <> FMasterItem.Volume then
                    FMasterItem.Volume := FWaveItem.Volume;
               if FWaveItem.Mute <> FMasterItem.Mute then
                    FMasterItem.Mute := FWaveItem.Mute;
            end else begin
               if FWaveItem.Volume <> FMasterItem.Volume then
                    FWaveItem.Volume := FMasterItem.Volume;
               if FWaveItem.Mute <> FMasterItem.Mute then
                    FWaveItem.Mute := FMasterItem.Mute;
            end;
        end;
    end;
    if Assigned(OnUpdate) then OnUpdate;
end;




class function TAudioEndPointWrapper.GetInstance(owner: TForm): TAudioEndPointWrapper;
var
    item: TAudioEndPointWrapper;
begin
    item := TAudioEndPointWrapper.Create(owner);
    item.listen;
    Result := item;
end;

procedure TAudioEndPointWrapper.listen;
begin
    FListener := TAudioEndPointListener.Create;
    FEndPoint.RegisterControlChangeNotify(FListener);
end;

constructor TAudioEndPointWrapper.Create(owner: TForm);
var
  clsid: TGUID;
  FEnumerator: IMMDeviceEnumerator;
  FEndpointDevice: IMMDevice;
  endPoint: IAudioEndpointVolume;

begin
  inherited Create;
  FActive := false;

  FEnumerator := CreateComObject(CLASS_IMMDeviceEnumerator) as IMMDeviceEnumerator;
  if not Failed( FEnumerator.GetDefaultAudioEndpoint(eRender, eConsole, FEndpointDevice)) then begin
      clsid := IID_IAudioEndpointVolume;
      if not Failed( FEndpointDevice.Activate(clsid, CLSCTX_ALL, nil, IUnknown(endPoint))) then begin
          FActive := true;
          FEndPoint := endPoint;

          FMemory := CreateFileMapping($FFFFFFFF, nil, PAGE_READWRITE, 0, sizeof(TBANDOWNER), PChar(BandOwnerMemory));
          if GetLastError <> 0 then FMemory := 0;
          WriteFMObj(owner);

      end else begin
          FEndPoint := nil;
      end;
  end else begin
      FEndPointDevice := nil;
  end;
end;

destructor TAudioEndPointWrapper.Destroy;
begin
    if FMemory <> 0 then CloseHandle(FMemory);
    if (FEndPoint <> nil) and (FListener <> nil) then
        FEndPoint.UnregisterControlChangeNotify(FListener);
    FListener := nil;
    FEndPoint := nil;
    inherited Destroy;
end;

function TAudioEndPointWrapper.active: boolean;
begin
    Result := FEndPoint <> nil;
end;


function TAudioEndPointWrapper.getVolume: integer;
var
    value: Single;
begin
    if FEndPoint.GetMasterVolumeLevelScalar(value) = S_OK then begin
        Result := Round(value * 100);
    end else begin
        Result := 0;
    end;
end;

function TAudioEndPointWrapper.getMute: boolean;
var
    value: bool;
begin
    if FEndPoint.GetMute(value) = S_OK then Result := value
    else Result := false;
end;

procedure TAudioEndPointWrapper.getDeviceList(deviceList: TStrings);
begin
    deviceList.Clear;
end;

procedure TAudioEndPointWrapper.selectTargetDevice;
begin
    // nothing to do
end;

procedure TAudioEndPointWrapper.ChangeMute;
begin
    if Active then begin
        FEndPoint.SetMute(IfThen(getMute, 0, 1), @GUID_NULL);
    end;

end;

procedure TAudioEndPointWrapper.setVolume(volume: Integer);
begin
    if Active then FEndPoint.SetMasterVolumeLevelScalar(volume/100.0, @GUID_NULL);
end;

procedure TAudioEndPointWrapper.refresh;
begin
    // nothing to do
end;


constructor TAudioEndPointListener.Create;
begin
    inherited Create;
end;

function TAudioEndPointListener.OnNotify(pNotify: PAUDIO_VOLUME_NOTIFICATION_DATA): HRESULT;
var
    ownerForm: THandle;
begin
    ownerForm := ReadFMObj;
    if ownerForm <> 0 then PostMessage(ownerForm, WM_APP, 0, 0);
    Result := S_OK;
end;

end.
