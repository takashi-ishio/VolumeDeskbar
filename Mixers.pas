{
    ミキサーコンポーネント
    Copyright (C) 2001, Vivas
}
unit Mixers;

//非GUIアプリに使う場合はNOCOMPONENTを定義することでTObjectからの継承になり若干軽量化できます
{$DEFINE NOCOMPONENT}

interface

uses
  Windows, Messages,
{$IFDEF VER120} // Delphi4
  Forms,
{$ENDIF}
{$IFDEF VER130} // Delphi5
  Forms,
{$ENDIF}
  Classes, SysUtils, MMSystem;

type
  TMixerControlType = (ctCustom, ctBass, ctEqualizer, ctFader, ctTreble, ctVolume,
                       ctMixer, ctMultipleSelect, ctMux, ctSingleSelect, ctBooleanMeter,
                       ctPeakMeter, ctSignedMeter, ctUnsignedMeter, ctDecibels,
                       ctPercent, ctSigned, ctUnsigned, ctPan, ctQsoundPan, ctSlider,
                       ctBoolean, ctButton, ctLoudness, ctMono, ctMute, ctOnOff,
                       ctStereoEnh, ctMicroTime, ctMilliTime, ctUnknown);
  TMixerControlTypes = set of TMixerControlType;

  TMixerControlStatus = set of (csDisabled, csMultiple, csUniform);

  TMixerLineType = (ltUndefined, ltDigital, ltLine, ltMicrophone, ltSynthesizer,
                    ltCompactDisk, ltTelephone, ltPcSpeaker, ltWaveOut, ltAuxiliary,
                    ltAnalog, ltUnknown, dtUndefined, dtDigital, dtLine,
                    dtMonitor, dtSpeakers, dtHeadphones, dtTelephone, dtWaveIn,
                    dtVoiceIn);
  TMixerLineTypes = set of TMixerLineType;

  TMixerValueType =(vtSigned, vtUnsigned, vtBoolean, vtListText);
  TMixerValueTypes = set of TMixerValueType;

const
  ctAll: TMixerControlTypes = [Low(TMixerControlType)..High(TMixerControlType)];
  ltAll: TMixerLineTypes = [Low(TMixerLineType)..ltUnknown];
  dtAll: TMixerLineTypes = [dtUndefined..High(TMixerLineType)];

type
  TMixer = class;
  TMixerItem = class;
  TMixerDev = class;

  TMixerOption = (moNoDeviceName, moNoLineName, moNoLineShortName, moNoControlName, moNoControlShortName, moNoTargetName, moNoControlBounds, moNoControlMetrics, moNoBalanceAutoUpdate);
  TMixerOptions = set of TMixerOption;

{$IFDEF NOCOMPONENT}
  TMixerTarget = class(TObject)
{$ELSE}
  TMixerTarget = class(TPersistent)
{$ENDIF}
  private
    FLineType: TMixerLineTypes;
    FControlType: TMixerControlTypes;
  published
    property LineType: TMixerLineTypes read FLineType write FLineType default [dtSpeakers, dtWaveIn, ltWaveOut, ltLine, ltSynthesizer, ltCompactDisk];
    property ControlType: TMixerControlTypes read FControlType write FControlType default [ctVolume, ctMute];
  end;

  TMixerUnsigned = packed record
    Value1, Value2: Cardinal;
  end;

  TMixerSigned = packed record
    Value1, Value2: Integer;
  end;

  TMixerVolume = packed record
    case Integer of
      0: (Mono: Cardinal);
      1: (Left, Right: Cardinal);
      2: (Volume: array [0..1] of TMixerControlDetailsUnsigned);
  end;

  TMixerSignedVolume = packed record
    case Integer of
      0: (Mono: Integer);
      1: (Left, Right: Integer);
      2: (Volume: array [0..1] of TMixerControlDetailsSigned);
  end;

  TMixerMute = packed record
    case Integer of
      0: (ValueBool: LongBool);
      1: (ValueInt: Longint);
      2: (Value: TMixerControlDetailsBoolean);
  end;

  // TMixerCtrl.Bounds
  PMixerCtrlBounds = ^TMixerCtrlBounds;
  TMixerCtrlBounds = packed record
    case Integer of
      0: (SignedMin, SignedlMax: Longint);
      1: (Min, Max: Cardinal);
      2: (Reserved: array[0..5] of Cardinal);
  end;

  // TMixerCtrl.Metrics
  PMixerCtrlMetrics = ^TMixerCtrlMetrics;
  TMixerCtrlMetrics = packed record
    case Integer of
      0: (Steps: Cardinal);
      1: (CustomData: Cardinal);
      2: (Reserved: array[0..5] of Cardinal);
  end;

  TMixerCtrl = class(TObject)
  private
    FParent: TMixerItem;
    FControlID: Cardinal;
    FControlType: TMixerControlType;
    FStatus: TMixerControlStatus;
    FMultipleItems: Cardinal;
    FName, FShortName: string;
    FBounds: PMixerCtrlBounds;
    FMetrics: PMixerCtrlMetrics;
  protected
    function GetBounds: TMixerCtrlBounds;
    function GetMetrics: TMixerCtrlMetrics;
  public
    constructor Create(const Control: TMixerControl; Options: TMixerOptions);
    destructor Destroy; override;
    property Parent: TMixerItem read FParent;
    property ControlID: Cardinal read FControlID;
    property ControlType: TMixerControlType read FControlType;
    property Status: TMixerControlStatus read FStatus;
    property MultipleItems: Cardinal read FMultipleItems;
    property Name: string read FName write FName;
    property ShortName: string read FShortName write FName;
    property Bounds: TMixerCtrlBounds read GetBounds;
    property Metrics: TMixerCtrlMetrics read GetMetrics;
  end;

  TMixerControlChangeEvent = procedure(Sender: TMixer; Dev: TMixerDev; Item: TMixerItem; Ctrl: TMixerCtrl) of object;
  TMixerLineChangeEvent = procedure(Sender: TMixer; Dev: TMixerDev; Item: TMixerItem) of object;

  PMixerMultipleItemData = ^TMixerMultipleItemData;
  TMixerMultipleItemData = record
    Name: string;
    Param1, Param2: Cardinal;
  end;

  TMixerMultipleItems = class(TObject)
  private
    FItem: TMixerItem;
    FControl: TMixerCtrl;
    FList: array of TMixerMultipleItemData;
    function GetSelectedIndex: Integer;
    procedure SetSelectedIndex(Value: Integer);
    function GetSelectedItem: TMixerItem;
    procedure SetSelectedItem(Value: TMixerItem);
    function GetItem(Index: Integer): PMixerMultipleItemData;
    procedure Refresh;
    procedure SetCtrl(Value: TMixerCtrl);
  protected
    procedure Clear;
  public
    constructor Create(AOwner: TMixerItem);
    destructor Destroy; override;
    function Count: Integer;
    function IndexOfParam1(Param: Cardinal): Integer;
    function IndexOfParam2(Param: Cardinal): Integer;
    function IndexOfName(const Name: string): Integer;
    function MixerItemOfIndex(Index: Integer): TMixerItem;
    property Ctrl: TMixerCtrl read FControl write SetCtrl;
    property SelectedItem: TMixerItem read GetSelectedItem write SetSelectedItem;
    property SelectedIndex: Integer read GetSelectedIndex write SetSelectedIndex;
    property Items[Index: Integer]: PMixerMultipleItemData read GetItem; default;
  end;

  TMixerItem = class(TObject)
  private
    FMixerDev: TMixerDev;
    FCtrlIndex: Integer;
    FChannel: Byte;
    FLineID: Cardinal;
    FLineType: TMixerLineType;
    FDestItem: TMixerItem;
    FDestNum: Cardinal;
    FName: string;
    FShortName: string;
    FTargetType: Cardinal;
    FTargetName: string;
    FBalance: Single;
  protected
    FMultipleItems: TMixerMultipleItems;
    function CalcBalance(Left, Right: Cardinal): Single;
    function GetCtrl(Index: Integer): TMixerCtrl;
    function GetVolumeCtrl: TMixerCtrl;
    function GetMuteCtrl: TMixerCtrl;
    function GetDestType: TMixerLineType; virtual;
    function GetRawVolume: TMixerVolume; virtual;
    procedure SetRawVolume(const Value: TMixerVolume); virtual;
    function GetVolume: Integer; virtual;
    procedure SetVolume(Value: Integer); virtual;
    function GetMute: Boolean; virtual;
    procedure SetMute(Value: Boolean); virtual;
    function GetBalance: Integer; virtual;
    procedure SetBalance(Value: Integer); virtual;
    function InitDetails(Control: TMixerCtrl; out Details: TMixerControlDetails): Cardinal;
    procedure InitMultipleItems;
    function GetMultipleItems: TMixerMultipleItems;
    function VolumeToMixerVolume(Value: Cardinal): TMixerVolume;
    function GetCount: Integer;
  public
    constructor Create(AMixerDev: TMixerDev; Line: TMixerLine; DestItem: TMixerItem; DestNum: Cardinal; Options: TMixerOptions);
    Destructor Destroy; override;
    function IsDestination: Boolean;
    function IndexOf(Ctrl: TMixerCtrl): Integer;
    function CtrlOfType(ControlTypes: TMixerControlTypes; Start: Integer = 0): TMixerCtrl;
    function CtrlOfTypeNext(PrevCtrl: TMixerCtrl): TMixerCtrl;
    function GetDetailsLength(Control: TMixerCtrl): Cardinal; virtual;
    procedure GetBoolean(Control: TMixerCtrl; out Value: array of TMixerControlDetailsBoolean); virtual;
    procedure SetBoolean(Control: TMixerCtrl; const Value: array of TMixerControlDetailsBoolean); virtual;
    procedure GetSigned(Control: TMixerCtrl; out Value: array of TMixerControlDetailsSigned); virtual;
    procedure SetSigned(Control: TMixerCtrl; const Value: array of TMixerControlDetailsSigned); virtual;
    procedure GetUnsigned(Control: TMixerCtrl; out Value: array of TMixerControlDetailsUnsigned); virtual;
    procedure SetUnsigned(Control: TMixerCtrl; const Value: array of TMixerControlDetailsUnsigned); virtual;
    procedure GetListText(Control: TMixerCtrl; out Value: array of TMixerControlDetailsListText); virtual;
    procedure SetListText(Control: TMixerCtrl; const Value: array of TMixerControlDetailsListText); virtual;
    function UpdateBalance: TMixerVolume;
    function SetVolumeEx(Step, Value: Integer): Boolean;
    function VolumeExists: Boolean;
    function MuteExists: Boolean;
    function HasCtrl: Boolean;
    property Device: TMixerDev read FMixerDev;
    property Ctrls[Index: Integer]: TMixerCtrl read GetCtrl; default;
    property Count: Integer read GetCount;
    property LineId: Cardinal read FLineId;
    property Name: string read FName;
    property LineType: TMixerLineType read FLineType;
    property Channel: Byte read FChannel;
    property DestType: TMixerLineType read GetDestType;
    property DestItem: TMixerItem read FDestItem;
    property DestNum: Cardinal read FDestNum;
    property ShortName: string read FShortName;
    property TargetName: string read FTargetName;
    property TargetType: Cardinal read FTargetType;
    property VolumeCtrl: TMixerCtrl read GetVolumeCtrl;
    property MuteCtrl: TMixerCtrl read GetMuteCtrl;
    property RawVolume: TMixerVolume read GetRawVolume write SetRawVolume;
    property Volume: Integer read GetVolume write SetVolume;
    property Mute: Boolean read GetMute write SetMute;
    property Balance: Integer read GetBalance write SetBalance;
    property RawBalance: Single read FBalance write FBalance;
    property MultipleItems: TMixerMultipleItems read GetMultipleItems;
  end;

  TMixerDevDriverVer = packed record
    Major, Minor: Word;
  end;

  TMixerDev = class(TObject)
  private
    FMixer: TMixer;
    FName: string;
    FHandle: HMIXER;
    FCount: Integer;
    FCtrlCount: Integer;
  protected
    ItemList: array of TMixerItem;
    CtrlList: array of TMixerCtrl;
    function RemoveItem(Item: TMixerItem): Integer;
    function GetItem(Index: Integer): TMixerItem; virtual;
    function Add(Line: TMixerLine; DestItem: TMixerItem; DestNum: Cardinal; Options: TMixerOptions): TMixerItem;
    function AddCtrl(const Control: TMixerControl; Options: TMixerOptions; Line: TMixerItem): Integer;
    procedure Clear; virtual;
  public
    constructor Create(AMixer: TMixer; Handle: HMIXER; const MixerCaps: TMixerCaps; Options: TMixerOptions);
    destructor Destroy; override;
    function IndexOf(Item: TMixerItem): Integer;
    function CtrlOfControlID(ControlID: Cardinal): TMixerCtrl;
    function ItemOfLineID(LineID: Cardinal): TMixerItem;
    function ItemOfType(LineType: TMixerLineType; Start: Integer = 0): TMixerItem;
    function ItemOfTypeNext(PrevItem: TMixerItem): TMixerItem;
    function ItemOfName(const Name: string; Start: Integer = 0): TMixerItem;
    function ItemOfNameNext(PrevItem: TMixerItem): TMixerItem;
    property Mixer: TMixer read FMixer;
    property Items[Index: Integer]: TMixerItem read GetItem; default;
    property Count: Integer read FCount;
    property Handle: HMIXER read FHandle;
    property Name: string read FName write FName;
  end;

  EMixerError = class(Exception)
  private
    FErrorCode: MMRESULT;
    FCtrl: TMixerCtrl;
  public
    constructor Create(const Message: string; ErrorCode: MMRESULT; Ctrl: TMixerCtrl);
    property ErrorCode: MMRESULT read FErrorCode write FErrorCode;
    property Ctrl: TMixerCtrl read FCtrl;
  end;

{$IFDEF NOCOMPONENT}
  TMixer = class(TObject)
{$ELSE}
  TMixer = class(TComponent)
{$ENDIF}
  private
    FAutoScan: Boolean;
    FEnableInvalidItem: Boolean;
    FInternalCallbackHandle: HWND;
    FCallbackHandle: HWND;
    FOnControlChange: TMixerControlChangeEvent;
    FOnLineChange: TMixerLineChangeEvent;
    FTarget: TMixerTarget;
    FOptions: TMixerOptions;
  protected
    DevList: array of TMixerDev;
    function GetItem(Index: Integer): TMixerDev; virtual;
    function GetPrimaryDev: TMixerDev; virtual;
    function GetCount: Integer; virtual;
    function Add(Handle: HMIXER; const MixerCaps: TMixerCaps; Options: TMixerOptions): TMixerDev; dynamic;
    procedure DoControlChange(Handle: HMIXER; ID: Cardinal); dynamic;
    procedure DoLineChange(Handle: HMIXER; ID: Cardinal); dynamic;
    function GetMasterVolume: Integer;
    procedure SetMasterVolume(Value: Integer);
    function GetMasterMute: Boolean;
    procedure SetMasterMute(Value: Boolean);
    function GetMaster: TMixerItem;
{$IFNDEF NOCOMPONENT}
    procedure Loaded; override;
{$ENDIF}
    function GetCallbackWindow: HWND; dynamic;
    procedure WndMethod(var Message: TMessage);
    function CreateMixerItem(AMixerDev: TMixerDev; Line: TMixerLine; DestItem: TMixerItem; DestNum: Cardinal; Options: TMixerOptions): TMixerItem; dynamic;
    function CreateMixerDev(Handle: HMIXER; const MixerCaps: TMixerCaps; Options: TMixerOptions): TMixerDev; dynamic;
    function CreateMixerCtrl(AMixerItem: TMixerItem; const Control: TMixerControl; Options: TMixerOptions): TMixerCtrl; dynamic;
  public
    procedure Scan; dynamic;
    procedure Clear;
{$IFDEF NOCOMPONENT}
    constructor Create;
{$ELSE}
    constructor Create(AOwner: TComponent); override;
{$ENDIF}
    destructor Destroy; override;
    function DevOfHandle(Handle: HMIXER): TMixerDev;
    function DevOfName(const Name: string): TMixerDev;
    property Devs[Index: Integer]: TMixerDev read GetItem; default;
    property PrimaryDevice: TMixerDev read GetPrimaryDev;
    property Count: Integer read GetCount;
    property MasterVolume: Integer read GetMasterVolume write SetMasterVolume;
    property MasterMute: Boolean read GetMasterMute write SetMasterMute;
    property Master: TMixerItem read GetMaster;
    property CallbackWindow: HWND read FCallbackHandle write FCallbackHandle;
  published
    property AutoScan: Boolean read FAutoScan write FAutoScan default True;
    property EnableInvalidItem: Boolean read FEnableInvalidItem write FEnableInvalidItem default False;
    property Target: TMixerTarget read FTarget write FTarget;
    property Options: TMixerOptions read FOptions write FOptions default [];
    property OnControlChange: TMixerControlChangeEvent read FOnControlChange write FOnControlChange;
    property OnLineChange: TMixerLineChangeEvent read FOnLineChange write FOnLineChange;
  end;

{$IFNDEF NOCOMPONENT}
procedure Register;
{$ENDIF}
function MMResultIs(ResultCode: MMRESULT; CreateException: Boolean = False; Ctrl: TMixerCtrl = nil): Boolean;
function MixerGetLineType(LineType: Cardinal): TMixerLineType;
function MixerGetControlType(ControlType: Cardinal): TMixerControlType;
function MixerControlTypeToStr(ControlType: TMixerControlType): string;
function MixerDestTypeToStr(Item: TMixerItem): string;
function MixerLineTypeToStr(LineType: TMixerLineType): string;
function MixerTargetTypeToStr(TargetType: Cardinal): string;
function MixerGetValueType(ControlType: TMixerControlType): TMixerValueTypes;
function Volume(Left, Right: Cardinal): TMixerVolume;

implementation

function Volume(Left, Right: Cardinal): TMixerVolume;
begin
  Result.Left := Left;
  Result.Right := Right;

end;

function Max(Value1, Value2: Integer): Integer;
begin
  if Value1 > Value2 then
    Result := Value1
  else
    Result := Value2;

end;

function MMResultIs(ResultCode: MMRESULT; CreateException: Boolean = False; Ctrl: TMixerCtrl = nil): Boolean;
var
  S: string;
begin
  Result := ResultCode = MMSYSERR_NOERROR;
  if CreateException and (not Result) then begin
    case ResultCode of
      MIXERR_INVALCONTROL: S := '無効なコントロールです';
      MIXERR_INVALLINE: S := '無効なラインです';
      MMSYSERR_BADDEVICEID: S := 'デバイスIDは不正です';
      MMSYSERR_INVALHANDLE: S := '無効なハンドルです';
      MMSYSERR_INVALPARAM: S := '無効なパラメータです';
      MMSYSERR_INVALFLAG: S := '無効なフラグです';
      MMSYSERR_NODRIVER: S := 'デバイスドライバがありません';
      MMSYSERR_NOMEM: S := 'メモリを割り当てられないかメモリをロックできません';
    else
      S := '不明なエラー:' + IntToStr(ResultCode);
    end;
    if Ctrl <> nil then
      S := S + '(' + Ctrl.Name + ')';
    raise EMixerError.Create(S, ResultCode, Ctrl);
  end;

end;

function MixerTargetTypeToStr(TargetType: Cardinal): string;
begin
  case TargetType of
    MIXERLINE_TARGETTYPE_AUX: Result := 'AUX';
    MIXERLINE_TARGETTYPE_MIDIIN: Result := 'MIDI IN';
    MIXERLINE_TARGETTYPE_MIDIOUT: Result := 'MIDI OUT';
    MIXERLINE_TARGETTYPE_UNDEFINED: Result := 'UNDEFINED';
    MIXERLINE_TARGETTYPE_WAVEIN: Result := 'WAVE IN';
    MIXERLINE_TARGETTYPE_WAVEOUT: Result := 'WAVE OUT';
  else
    Result := 'Unknown';
  end;

end;

function MixerGetLineType(LineType: Cardinal): TMixerLineType;
begin
  case LineType of
    MIXERLINE_COMPONENTTYPE_DST_UNDEFINED:  Result := dtUndefined;
    MIXERLINE_COMPONENTTYPE_DST_DIGITAL:    Result := dtDigital;
    MIXERLINE_COMPONENTTYPE_DST_LINE:       Result := dtLine;
    MIXERLINE_COMPONENTTYPE_DST_MONITOR:    Result := dtMonitor;
    MIXERLINE_COMPONENTTYPE_DST_SPEAKERS:   Result := dtSpeakers;
    MIXERLINE_COMPONENTTYPE_DST_HEADPHONES: Result := dtHeadphones;
    MIXERLINE_COMPONENTTYPE_DST_TELEPHONE:  Result := dtTelephone;
    MIXERLINE_COMPONENTTYPE_DST_WAVEIN:     Result := dtWaveIn;
    MIXERLINE_COMPONENTTYPE_DST_VOICEIN:    Result := dtVoiceIn;

    MIXERLINE_COMPONENTTYPE_SRC_UNDEFINED:  Result := ltUndefined;
    MIXERLINE_COMPONENTTYPE_SRC_DIGITAL:    Result := ltDigital;
    MIXERLINE_COMPONENTTYPE_SRC_LINE:       Result := ltLine;
    MIXERLINE_COMPONENTTYPE_SRC_MICROPHONE: Result := ltMicrophone;
    MIXERLINE_COMPONENTTYPE_SRC_SYNTHESIZER:Result := ltSynthesizer;
    MIXERLINE_COMPONENTTYPE_SRC_COMPACTDISC:Result := ltCompactDisk;
    MIXERLINE_COMPONENTTYPE_SRC_TELEPHONE:  Result := ltTelephone;
    MIXERLINE_COMPONENTTYPE_SRC_PCSPEAKER:  Result := ltPcspeaker;
    MIXERLINE_COMPONENTTYPE_SRC_WAVEOUT:    Result := ltWaveOut;
    MIXERLINE_COMPONENTTYPE_SRC_AUXILIARY:  Result := ltAuxiliary;
    MIXERLINE_COMPONENTTYPE_SRC_ANALOG:     Result := ltAnalog;
  else
    Result := ltUnknown;
  end;

end;

function MixerLineTypeToStr(LineType: TMixerLineType): string;
const
  LINETYPETOSTRING: array [TMixerLineType] of string = (
    'Undefined', // ltUndefined
    'Digital', // ltDigital
    'Line', // ltLine
    'Microphone', // ltMicrophone
    'Synthesizer', // ltSynthesizer
    'CompactDisk', // ltCompactDisk
    'Telephone', // ltTelephone
    'PcSpeaker', // ltPcSpeaker
    'WaveOut', // ltWaveOut
    'Auxiliary', // ltAuxiliary
    'Analog', // ltAnalog
    'Unknown', // ltUnknown
    'Undefined', // dtUndefined
    'Digital', // dtDigital
    'Line', // dtLine
    'Monitor', // dtMonitor
    'Speakers', // dtSpeakers
    'Headphones', // dtHeadphones
    'Telephone', // dtTelephone
    'WaveIn', // dtWaveIn
    'Voice' // dtVoice
  );
begin
  Result := LINETYPETOSTRING[LineType];

end;

function MixerGetControlStatus(ControlStatus: Cardinal): TMixerControlStatus;
begin
  Result := [];
  if ControlStatus and MIXERCONTROL_CONTROLF_UNIFORM > 0 then
    Result := Result + [csUniform];
  if ControlStatus and MIXERCONTROL_CONTROLF_MULTIPLE > 0 then
    Result := Result + [csMultiple];
  if ControlStatus and MIXERCONTROL_CONTROLF_DISABLED > 0 then
    Result := Result + [csDisabled];

end;

function MixerGetControlType(ControlType: Cardinal): TMixerControlType;
begin
  case ControlType of
    MIXERCONTROL_CONTROLTYPE_CUSTOM: Result := ctCustom;

    {MIXERCONTROL_CT_CLASS_FADER}
    MIXERCONTROL_CONTROLTYPE_BASS: Result := ctBass;
    MIXERCONTROL_CONTROLTYPE_EQUALIZER: Result := ctEqualizer;
    MIXERCONTROL_CONTROLTYPE_FADER: Result := ctFader;
    MIXERCONTROL_CONTROLTYPE_TREBLE: Result := ctTreble;
    MIXERCONTROL_CONTROLTYPE_VOLUME: Result := ctVolume;

    {MIXERCONTROL_CT_CLASS_LIST}
    MIXERCONTROL_CONTROLTYPE_MIXER: Result := ctMixer;
    MIXERCONTROL_CONTROLTYPE_MULTIPLESELECT: Result := ctMultipleSelect;
    MIXERCONTROL_CONTROLTYPE_MUX: Result := ctMux;
    MIXERCONTROL_CONTROLTYPE_SINGLESELECT: Result := ctSingleSelect;

    {MIXERCONTROL_CT_CLASS_METER}
    MIXERCONTROL_CONTROLTYPE_BOOLEANMETER: Result := ctBooleanMeter;
    MIXERCONTROL_CONTROLTYPE_PEAKMETER: Result := ctPeakMeter;
    MIXERCONTROL_CONTROLTYPE_SIGNEDMETER: Result := ctSignedMeter;
    MIXERCONTROL_CONTROLTYPE_UNSIGNEDMETER: Result := ctUnsignedMeter;

    {MIXERCONTROL_CT_CLASS_NUMBER}
    MIXERCONTROL_CONTROLTYPE_DECIBELS: Result := ctDecibels;
    MIXERCONTROL_CONTROLTYPE_PERCENT: Result := ctPercent;
    MIXERCONTROL_CONTROLTYPE_SIGNED: Result := ctSigned;
    MIXERCONTROL_CONTROLTYPE_UNSIGNED: Result := ctUnsigned;

    {MIXERCONTROL_CT_CLASS_SLIDER}
    MIXERCONTROL_CONTROLTYPE_PAN: Result := ctPan;
    MIXERCONTROL_CONTROLTYPE_QSOUNDPAN: Result := ctQsoundPan;
    MIXERCONTROL_CONTROLTYPE_SLIDER: Result := ctSlider;

    {MIXERCONTROL_CT_CLASS_SWITCH}
    MIXERCONTROL_CONTROLTYPE_BOOLEAN: Result := ctBoolean;
    MIXERCONTROL_CONTROLTYPE_BUTTON: Result := ctButton;
    MIXERCONTROL_CONTROLTYPE_LOUDNESS: Result := ctLoudness;
    MIXERCONTROL_CONTROLTYPE_MONO: Result := ctMono;
    MIXERCONTROL_CONTROLTYPE_MUTE: Result := ctMute;
    MIXERCONTROL_CONTROLTYPE_ONOFF: Result := ctOnOff;
    MIXERCONTROL_CONTROLTYPE_STEREOENH: Result := ctStereoEnh;

    { MIXERCONTROL_CT_CLASS_TIME }
    MIXERCONTROL_CONTROLTYPE_MICROTIME: Result := ctMicroTime;
    MIXERCONTROL_CONTROLTYPE_MILLITIME: Result := ctMilliTime;
  else
    Result := ctUnknown;
  end;

end;

function MixerControlTypeToStr(ControlType: TMixerControlType): string;
const
  CONTROLTYPETOSTRING: array [TMixerControlType] of string = (
    'Custom', // ctCustom

    {MIXERCONTROL_CT_CLASS_FADER}
    'Bass', // ctBass
    'Equalizer', // ctEqualizer
    'Fader', // ctFader
    'Treble', // ctTreble
    'Volume', // ctVolume

    {MIXERCONTROL_CT_CLASS_LIST}
    'Mixer', // ctMixer
    'MultipleSelect', // ctMultipleSelect
    'Mux', // ctMux
    'SingleSelect', // ctSingleSelect

    {MIXERCONTROL_CT_CLASS_METER}
    'BooleanMeter', // ctBooleanMeter
    'PeakMeter', // ctPeakMeter
    'SignedMeter', // ctSignedMeter
    'UnsignedMeter', // ctUnsignedMeter

    {MIXERCONTROL_CT_CLASS_NUMBER}
    'Decibels', // ctDecibels
    'Percent', // ctPercent
    'Signed', // ctSigned
    'Unsigned', // ctUnsigned

    {MIXERCONTROL_CT_CLASS_SLIDER}
    'Pan', // ctPan
    'QsoundPan', // ctQsoundPan
    'Slider', // ctSlider

    {MIXERCONTROL_CT_CLASS_SWITCH}
    'Boolean', // ctBoolean
    'Button', // ctButton
    'Loudness', // ctLoudness
    'Mono', // ctMono
    'Mute', // ctMute
    'OnOff', // ctOnOff
    'StereoEnh', // ctStereoEnh

    { MIXERCONTROL_CT_CLASS_TIME }
    'MicroTime', // ctMicroTime
    'MilliTime', // ctMilliTime

    'Unknow' // ctUnknow
  );

begin
  Result := CONTROLTYPETOSTRING[ControlType];

end;

function MixerDestTypeToStr(Item: TMixerItem): string;
var
  Line: TMixerLine;
begin
  Result := '';
  case Item.DestType of
    dtSpeakers: Result := '再生';
    dtWaveIn: Result := '録音';
  else
    ZeroMemory(@Line, SizeOf(Line));
    Line.cbStruct := SizeOf(Line);
    Line.dwDestination := Item.FDestNum;
    if MMResultIs(mixerGetLineInfo(Item.FMixerDev.Handle, @Line, MIXER_GETLINEINFOF_DESTINATION or MIXER_OBJECTF_HMIXER)) then
      Result := Line.szName
    else
      case Item.DestType of
        dtUndefined: Result := '不明';
        dtDigital: Result := 'デジタル';
        dtLine: Result := 'ライン';
        dtMonitor: Result := 'モニター';
//        dtSpeakers: Result := '再生';
        dtHeadphones: Result := 'ヘッドフォン';
        dtTelephone: Result := 'テレフォン';
//        dtWaveIn: Result := '録音';
        dtVoiceIn: Result := '音声入力';
      end;
  end;

end;

function MixerGetValueType(ControlType: TMixerControlType): TMixerValueTypes;
begin
  case ControlType of
    ctBooleanMeter, ctBoolean, ctButton, ctLoudness, ctMono, ctMute, ctOnOff,
    ctStereoEnh, ctMixer, ctMultipleSelect, ctMux, ctSingleSelect:
      Result := [vtBoolean];
    ctPeakMeter, ctSignedMeter, ctSigned, ctDecibels, ctPan, ctQsoundPan, ctSlider:
      Result := [vtSigned];
    ctUnsignedMeter, ctUnsigned, ctBass, ctEqualizer, ctFader, ctTreble, ctVolume,
    ctMicroTime, ctMilliTime, ctPercent:
      Result := [vtUnsigned];
  else
    Result := [];
  end;
  case ControlType of
    ctMixer, ctMultipleSelect, ctMux, ctSingleSelect, ctEqualizer:
      Result := Result + [vtListText];
  end;

end;

function ToProperString(const S: array of Char): string;
var
  Temp: PChar;
  Size: Integer;
  L: Integer;
begin
  Size := High(S) +2;
  GetMem(Temp, Size);
  try
    ZeroMemory(Temp, Size);
    CopyMemory(Temp, @S[0], Size -1);
    Result := Temp;
  finally
    FreeMem(Temp, Size);
  end;
  L := Length(Result);
  if (L > 0) and (ByteType(Result, L) = mbLeadByte) then
    Delete(Result, L, 1);

end;

{== EMixerError ===============================================================}

constructor EMixerError.Create(const Message: string; ErrorCode: MMRESULT; Ctrl: TMixerCtrl);
begin
  FErrorCode := ErrorCode;
  FCtrl := Ctrl;
  inherited Create(Message);

end;

{== TMixerMultipleItems =======================================================}

constructor TMixerMultipleItems.Create(AOwner: TMixerItem);
begin
  inherited Create;
  FItem := AOwner;

end;

destructor TMixerMultipleItems.Destroy;
begin
  Clear;
  inherited;

end;

function TMixerMultipleItems.Count: Integer;
begin
  Result := Length(FList);

end;

procedure TMixerMultipleItems.Clear;
begin
  SetLength(FList, 0);

end;

function TMixerMultipleItems.GetItem(Index: Integer): PMixerMultipleItemData;
begin
  if (Index >= Count) or (Index < 0) then
    Result := nil
  else
    Result := @FList[Index];

end;

procedure TMixerMultipleItems.SetCtrl(Value: TMixerCtrl);
begin
  FControl := Value;
  Refresh;

end;

function TMixerMultipleItems.IndexOfParam1(Param: Cardinal): Integer;
begin
  for Result := 0 to High(FList) do
    if FList[Result].Param1 = Param then
      Exit;
  Result := -1;

end;

function TMixerMultipleItems.IndexOfParam2(Param: Cardinal): Integer;
begin
  for Result := 0 to High(FList) do
    if FList[Result].Param2 = Param then
      Exit;
  Result := -1;

end;

function TMixerMultipleItems.IndexOfName(const Name: string): Integer;
begin
  for Result := 0 to High(FList) do
    if AnsiSameText(FList[Result].Name, Name) then
      Exit;
  Result := -1;

end;

function TMixerMultipleItems.MixerItemOfIndex(Index: Integer): TMixerItem;
begin
  if (Index >= Count) or (Index < 0) then
    Result := nil
  else
    Result := FItem.Device.ItemOfLineID(FList[Index].Param1);

end;

procedure TMixerMultipleItems.Refresh;
var
  I, L: Cardinal;
  ListText: array of TMixerControlDetailsListText;
begin
  Clear;
  if Assigned(FControl) then begin
    L := FItem.GetDetailsLength(FControl);
    SetLength(ListText, L);
    FItem.GetListText(FControl, ListText);
    SetLength(FList, Length(ListText));
    for I := 0 to High(ListText) do
      with ListText[I] do begin
        FList[I].Name := ToProperString(szName);
        FList[I].Param1 := dwParam1;
        FList[I].Param2 := dwParam2;
      end;
  end;

end;

function TMixerMultipleItems.GetSelectedIndex: Integer;
var
  Data: array of TMixerControlDetailsBoolean;
  L: Cardinal;
begin
  Result := -1;
  if (FControl = nil) or (not (FControl.ControlType in [ctMux, ctSingleSelect])) then
    Exit;
  L := FItem.GetDetailsLength(FControl);
  if L = 0 then
    Exit;
  SetLength(Data, L);
  FItem.GetBoolean(FControl, Data);
  for Result := 0 to High(Data) do
    if Data[Result].fValue <> 0 then
      Exit;
  Result := -1;

end;

procedure TMixerMultipleItems.SetSelectedIndex(Value: Integer);
var
  Data: array of TMixerControlDetailsBoolean;
  I: Integer;
  L: Cardinal;
begin
  if (FControl = nil) or (not (FControl.ControlType in [ctMux, ctSingleSelect])) then
    Exit;
  L := FItem.GetDetailsLength(FControl);
  if L = 0 then
    Exit;
  SetLength(Data, L);
  FItem.GetBoolean(FControl, Data);
  if Value in [0..High(Data)] then begin
    if Data[Value].fValue <> 0 then
      Exit;
    for I := 0 to High(Data) do
      Data[I].fValue := Ord(I = Value);
    FItem.SetBoolean(FControl, Data);
  end;

end;

function TMixerMultipleItems.GetSelectedItem: TMixerItem;
var
  Index: Integer;
begin
  Result := nil;
  Index := GetSelectedIndex;
  if (Index < 0) or (Index >= Count) then
    Exit;
  Result := MixerItemOfIndex(Index);

end;

procedure TMixerMultipleItems.SetSelectedItem(Value: TMixerItem);
var
  Index, NewIndex: Integer;
begin
  Index := GetSelectedIndex;
  if Index < 0 then
    Exit;
  NewIndex := IndexOfParam1(Value.LineId);
  if NewIndex = -1 then
    Exit;
  if Index >= Count then begin
    Refresh;
    Index := GetSelectedIndex;
    if (Index < 0) or (Index >= Count) then
      Exit;
  end;
  if Index = NewIndex then
    Exit;
  SetSelectedIndex(NewIndex);

end;

{== TMixerCtrl ================================================================}

constructor TMixerCtrl.Create(const Control: TMixerControl; Options: TMixerOptions);
begin
  with Control do begin
    FControlID := dwControlID;
    FControlType := MixerGetControlType(dwControlType);
    FStatus := MixerGetControlStatus(fdwControl);
    FMultipleItems := cMultipleItems;
    if not (moNoControlName in Options) then
      FName := ToProperString(szName);
    if not (moNoControlShortName in Options) then
      FShortName := ToProperString(szShortName);
    if not (moNoControlBounds in Options) then begin
      New(FBounds);
      FBounds^ := TMixerCtrlBounds(Bounds);
    end;
    if not (moNoControlMetrics in Options) then begin
      New(FMetrics);
      FMetrics^ := TMixerCtrlMetrics(Metrics);
    end;
  end;

end;

destructor TMixerCtrl.Destroy;
begin
  if Assigned(FBounds) then
    Dispose(FBounds);
  if Assigned(FMetrics) then
    Dispose(FMetrics);
  inherited;

end;

function TMixerCtrl.GetBounds: TMixerCtrlBounds;
begin
  if Assigned(FBounds) then
    Result := FBounds^
  else
    ZeroMemory(@Result, SizeOf(TMixerCtrlBounds));

end;

function TMixerCtrl.GetMetrics: TMixerCtrlMetrics;
begin
  if Assigned(FMetrics) then
    Result := FMetrics^
  else
    ZeroMemory(@Result, SizeOf(TMixerCtrlMetrics));

end;

{== TMixerDev =================================================================}

constructor TMixerDev.Create(AMixer: TMixer; Handle: HMIXER; const MixerCaps: TMixerCaps; Options: TMixerOptions);
begin
  FMixer := AMixer;
  FHandle := Handle;
  if not (moNoDeviceName in Options) then
    FName := MixerCaps.szPname;

end;

destructor TMixerDev.Destroy;
begin
  Clear;
  mixerClose(FHandle);

end;

procedure TMixerDev.Clear;
var
  I: Integer;
begin
  for I := 0 to FCount -1 do
    FreeAndNil(ItemList[I]);
  FCount := 0;
  for I := 0 to FCtrlCount -1 do
    FreeAndNil(CtrlList[I]);
  FCtrlCount := 0;

end;

function TMixerDev.GetItem(Index: Integer): TMixerItem;
begin
  if Index >= FCount then
    Result := nil
  else
    Result := ItemList[Index];

end;

function TMixerDev.ItemOfType(LineType: TMixerLineType; Start: Integer = 0): TMixerItem;
var
  I: Integer;
begin
  for I := Start to FCount -1 do begin
    Result := ItemList[I];
    if Result.LineType = LineType then
      Exit;
  end;
  Result := nil;

end;

function TMixerDev.IndexOf(Item: TMixerItem): Integer;
begin
  for Result := 0 to FCount -1 do
    if ItemList[Result] = Item then
      Exit;
  Result := -1;

end;

function TMixerDev.RemoveItem(Item: TMixerItem): Integer;
begin
  Result := IndexOf(Item);
  if Result = -1 then
    Exit;
  if Result < (FCount -1) then
    MoveMemory(@ItemList[Result], @ItemList[Result +1], FCount -1 - Result);
  Dec(FCount);
  Item.Free;

end;

function TMixerDev.ItemOfTypeNext(PrevItem: TMixerItem): TMixerItem;
var
  Index: Integer;
begin
  Result := nil;
  if PrevItem = nil then
    Exit;
  Index := IndexOf(PrevItem);
  if Index <> -1 then
    Result := ItemOfType(PrevItem.LineType, Index +1);

end;

function TMixerDev.ItemOfName(const Name: string; Start: Integer = 0): TMixerItem;
var
  I: Integer;
begin
  for I := Start to FCount -1 do begin
    Result := ItemList[I];
    if Result.Name = Name then
      Exit;
  end;
  Result := nil;

end;

function TMixerDev.ItemOfNameNext(PrevItem: TMixerItem): TMixerItem;
var
  Index: Integer;
begin
  Result := nil;
  if PrevItem = nil then
    Exit;
  Index := IndexOf(PrevItem);
  if Index <> -1 then
    Result := ItemOfName(PrevItem.Name, Index +1);

end;

function TMixerDev.Add(Line: TMixerLine; DestItem: TMixerItem; DestNum: Cardinal; Options: TMixerOptions): TMixerItem;
var
  Index: Integer;
begin
//  Result := TMixerItem.Create(Self, Line, DestItem, DestNum, Options);
  Result := FMixer.CreateMixerItem(Self, Line, DestItem, DestNum, Options);
  Index := FCount;
  if Index >= Length(ItemList) then
    SetLength(ItemList, Index +4);
  ItemList[Index] := Result;
  Inc(FCount);

end;

function TMixerDev.AddCtrl(const Control: TMixerControl; Options: TMixerOptions; Line: TMixerItem): Integer;
var
  Index: Integer;
  Ctrl: TMixerCtrl;
begin
  Ctrl := FMixer.CreateMixerCtrl(Line, Control, Options);
  Index := FCtrlCount;
  if Index >= Length(CtrlList) then
    SetLength(CtrlList, Index +8);
  CtrlList[Index] := Ctrl;
  Inc(FCtrlCount);
  Result := Index;

end;

function TMixerDev.CtrlOfControlID(ControlID: Cardinal): TMixerCtrl;
var
  I: Integer;
begin
  for I := 0 to FCtrlCount -1 do begin
    Result := CtrlList[I];
    if Result.ControlID = ControlID then
      Exit;
  end;
  Result := nil;

end;

function TMixerDev.ItemOfLineID(LineID: Cardinal): TMixerItem;
var
  I: Integer;
begin
  for I := 0 to FCount -1 do begin
    Result := ItemList[I];
    if Result.LineID = LineID then
      Exit;
  end;
  Result := nil;

end;

{== TMixerItem ================================================================}

constructor TMixerItem.Create(AMixerDev: TMixerDev; Line: TMixerLine; DestItem: TMixerItem; DestNum: Cardinal; Options: TMixerOptions);
begin
  FCtrlIndex := -1;
  FBalance := 1.0;

  FDestItem := DestItem;
  FMixerDev := AMixerDev;

  FLineID := Line.dwLineID;
  FLineType := MixerGetLineType(Line.dwComponentType);
  FChannel := Line.cChannels;
  if not (moNoLineName in Options) then
    FName := ToProperString(Line.szName);
  if not (moNoLineShortName in Options) then
    FShortName := ToProperString(Line.szShortName);
  if not (moNoTargetName in Options) then
    FTargetName := ToProperString(Line.Target.szPname);
  FTargetType := Line.Target.dwType;
  FDestNum := DestNum;

end;

destructor TMixerItem.Destroy;
begin
  if Assigned(FMultipleItems) then
    FMultipleItems.Free;
  inherited;

end;

function TMixerItem.GetDetailsLength(Control: TMixerCtrl): Cardinal;
begin
  if csUniform in Control.Status then
    Result := 1
  else
    Result := Channel;
  if csMultiple in Control.Status then
    Result := Result * Control.MultipleItems;

end;

function TMixerItem.InitDetails(Control: TMixerCtrl; out Details: TMixerControlDetails): Cardinal;
begin
  if Control.FParent <> Self then
    MMResultIs(MMSYSERR_INVALPARAM, True, Control);
  ZeroMemory(@Details, SizeOf(TMixerControlDetails));
  Details.cbStruct := SizeOf(TMixerControlDetails);
  Details.dwControlID := Control.FControlID;
  if csUniform in Control.Status then
    Details.cChannels := 1
  else
    Details.cChannels := Channel;
  Result := Details.cChannels;
  if csMultiple in Control.Status then begin
    Result := Result * Control.MultipleItems;
    Details.cMultipleItems := Control.MultipleItems;
  end;

end;

procedure TMixerItem.GetBoolean(Control: TMixerCtrl; out Value: array of TMixerControlDetailsBoolean);
var
  Details: TMixerControlDetails;
  Size: Integer;
begin
  if not (vtBoolean in MixerGetValueType(Control.ControlType)) then
    MMResultIs(MMSYSERR_INVALPARAM, True, Control);
  Size := InitDetails(Control, Details) * SizeOf(TMixerControlDetailsBoolean);
  if SizeOf(Value) < Size then
    MMResultIs(MMSYSERR_INVALPARAM, True, Control);
  ZeroMemory(@Value[0], SizeOf(Value));
  Details.cbDetails := SizeOf(TMixerControlDetailsBoolean);
  Details.paDetails := @Value[0];
  MMResultIs(mixerGetControlDetails(FMixerDev.Handle, @Details, MIXER_OBJECTF_HMIXER or MIXER_GETCONTROLDETAILSF_VALUE), True, Control);

end;

procedure TMixerItem.SetBoolean(Control: TMixerCtrl; const Value: array of TMixerControlDetailsBoolean);
var
  Details: TMixerControlDetails;
  Size: Integer;
begin
  if not (vtBoolean in MixerGetValueType(Control.ControlType)) then
    MMResultIs(MMSYSERR_INVALPARAM, True, Control);
  Size := InitDetails(Control, Details) * SizeOf(TMixerControlDetailsBoolean);
  if SizeOf(Value) < Size then
    MMResultIs(MMSYSERR_INVALPARAM, True, Control);
  Details.cbDetails := SizeOf(TMixerControlDetailsBoolean);
  Details.paDetails := @Value[0];
  MMResultIs(mixerSetControlDetails(FMixerDev.Handle, @Details, MIXER_OBJECTF_HMIXER or MIXER_SETCONTROLDETAILSF_VALUE), True, Control);

end;

procedure TMixerItem.GetListText(Control: TMixerCtrl; out Value: array of TMixerControlDetailsListText);
var
  Details: TMixerControlDetails;
  Size: Integer;
begin
  if not (vtListText in MixerGetValueType(Control.ControlType)) then
    MMResultIs(MMSYSERR_INVALPARAM, True, Control);
  Size := InitDetails(Control, Details) * SizeOf(TMixerControlDetailsListText);
  if SizeOf(Value) < Size then
    MMResultIs(MMSYSERR_INVALPARAM, True, Control);
  ZeroMemory(@Value[0], SizeOf(Value));
  Details.cbDetails := SizeOf(TMixerControlDetailsListText);
  Details.paDetails := @Value[0];
  MMResultIs(mixerGetControlDetails(FMixerDev.Handle, @Details, MIXER_OBJECTF_HMIXER or MIXER_GETCONTROLDETAILSF_LISTTEXT), True, Control);

end;

procedure TMixerItem.SetListText(Control: TMixerCtrl; const Value: array of TMixerControlDetailsListText);
begin
  if not (vtListText in MixerGetValueType(Control.ControlType)) then
    MMResultIs(MMSYSERR_INVALPARAM, True, Control);
  ZeroMemory(@Value[0], SizeOf(Value));

end;

procedure TMixerItem.GetSigned(Control: TMixerCtrl; out Value: array of TMixerControlDetailsSigned);
var
  Details: TMixerControlDetails;
  Size: Integer;
begin
  if not (vtSigned in MixerGetValueType(Control.ControlType)) then
    MMResultIs(MMSYSERR_INVALPARAM, True, Control);
  Size := InitDetails(Control, Details) * SizeOf(TMixerControlDetailsSigned);
  if SizeOf(Value) < Size then
    MMResultIs(MMSYSERR_INVALPARAM, True, Control);
  ZeroMemory(@Value[0], SizeOf(Value));
  Details.cbDetails := SizeOf(TMixerControlDetailsSigned);
  Details.paDetails := @Value[0];
  MMResultIs(mixerGetControlDetails(FMixerDev.Handle, @Details, MIXER_OBJECTF_HMIXER or MIXER_GETCONTROLDETAILSF_VALUE), True, Control);

end;

procedure TMixerItem.SetSigned(Control: TMixerCtrl; const Value: array of TMixerControlDetailsSigned);
var
  Details: TMixerControlDetails;
  Size: Integer;
begin
  if not (vtSigned in MixerGetValueType(Control.ControlType)) then
    MMResultIs(MMSYSERR_INVALPARAM, True, Control);
  Size := InitDetails(Control, Details) * SizeOf(TMixerControlDetailsSigned);
  if SizeOf(Value) < Size then
    MMResultIs(MMSYSERR_INVALPARAM, True, Control);
  Details.cbDetails := SizeOf(TMixerControlDetailsSigned);
  Details.paDetails := @Value[0];
  MMResultIs(mixerSetControlDetails(FMixerDev.Handle, @Details, MIXER_OBJECTF_HMIXER or MIXER_SETCONTROLDETAILSF_VALUE), True, Control);

end;

procedure TMixerItem.GetUnsigned(Control: TMixerCtrl; out Value: array of TMixerControlDetailsUnsigned);
var
  Details: TMixerControlDetails;
  Size: Integer;
begin
  if not (vtUnsigned in MixerGetValueType(Control.ControlType)) then
    MMResultIs(MMSYSERR_INVALPARAM, True, Control);
  Size := InitDetails(Control, Details) * SizeOf(TMixerControlDetailsUnsigned);
  if SizeOf(Value) < Size then
    MMResultIs(MMSYSERR_INVALPARAM, True, Control);
  ZeroMemory(@Value[0], SizeOf(Value));
  Details.cbDetails := SizeOf(TMixerControlDetailsUnsigned);
  Details.paDetails := @Value[0];
  MMResultIs(mixerGetControlDetails(FMixerDev.Handle, @Details, MIXER_OBJECTF_HMIXER or MIXER_GETCONTROLDETAILSF_VALUE), True, Control);

end;

procedure TMixerItem.SetUnsigned(Control: TMixerCtrl; const Value: array of TMixerControlDetailsUnsigned);
var
  Details: TMixerControlDetails;
  Size: Integer;
begin
  if not (vtUnsigned in MixerGetValueType(Control.ControlType)) then
    MMResultIs(MMSYSERR_INVALPARAM, True, Control);
  Size := InitDetails(Control, Details) * SizeOf(TMixerControlDetailsUnsigned);
  if SizeOf(Value) < Size then
    MMResultIs(MMSYSERR_INVALPARAM, True, Control);
  Details.cbDetails := SizeOf(TMixerControlDetailsUnsigned);
  Details.paDetails := @Value[0];
  MMResultIs(mixerSetControlDetails(FMixerDev.Handle, @Details, MIXER_OBJECTF_HMIXER or MIXER_SETCONTROLDETAILSF_VALUE), True, Control);

end;

function TMixerItem.IsDestination: Boolean;
begin
  Result := FDestItem = nil;

end;

function TMixerItem.HasCtrl: Boolean;
begin
  Result := FCtrlIndex >= 0;

end;

function TMixerItem.UpdateBalance: TMixerVolume;
var
  I: Single;
begin
  Result := GetRawVolume;
  with Result do
    I := CalcBalance(Left, Right);
  if Abs(FBalance - I) > (FBalance * 0.001) then
    FBalance := I;

end;

function TMixerItem.VolumeExists: Boolean;
begin
  Result := GetVolumeCtrl <> nil;

end;

function TMixerItem.MuteExists: Boolean;
begin
  Result := GetMuteCtrl <> nil;

end;

function TMixerItem.CtrlOfType(ControlTypes: TMixerControlTypes; Start: Integer = 0): TMixerCtrl;
var
  I: Integer;
begin
  Result := nil;
  if not HasCtrl then
    Exit;
  for I := FCtrlIndex + Start to FMixerDev.FCtrlCount -1 do begin
    Result := FMixerDev.CtrlList[I];
    if Result.FParent <> Self then
      Break;
    if Result.ControlType in ControlTypes then
      Exit;
  end;
  Result := nil;

end;

function TMixerItem.IndexOf(Ctrl: TMixerCtrl): Integer;
var
  I: Integer;
begin
  Result := -1;
  if not HasCtrl then
    Exit;
  for I := FCtrlIndex to FMixerDev.FCtrlCount -1 do
    if FMixerDev.CtrlList[I].FParent <> Self then
      Exit
    else
      if FMixerDev.CtrlList[I] = Ctrl then begin
        Result := I - FCtrlIndex;
        Exit;
      end;

end;

function TMixerItem.CtrlOfTypeNext(PrevCtrl: TMixerCtrl): TMixerCtrl;
var
  Index: Integer;
begin
  Result := nil;
  if PrevCtrl = nil then
    Exit;
  Index := IndexOf(PrevCtrl);
  if Index <> -1 then
    Result := CtrlOfType([PrevCtrl.ControlType], Index +1);

end;

function TMixerItem.CalcBalance(Left, Right: Cardinal): Single;
begin
  Result := FBalance;
  if FChannel = 1 then
    Exit;
  if Left + Right < 3000 then
    Exit;
  if Left = 0 then begin
    Result := $1FFFF;
    Exit;
  end;
  if Right = 0 then begin
    Result := 0;
    Exit;
  end;
  Result := Right / Left;

end;

function TMixerItem.GetBalance: Integer;
begin
  Result := Round(FBalance / (FBalance +1) * 100);

end;

procedure TMixerItem.SetBalance(Value: Integer);
var
  V: Integer;
begin
  V := GetVolume;

  if Value <= 0 then
    FBalance := 0
  else if Value >= 100 then
    FBalance := $1FFFF
  else
    FBalance := Value / (100 - Value);

  SetVolume(V);

end;

function TMixerItem.VolumeToMixerVolume(Value: Cardinal): TMixerVolume;
begin
  Value := Round($FFFF * (Value / 100));
  ZeroMemory(@Result, SizeOf(TMixerVolume));
  if Channel < 2 then
    Result.Mono := Value
  else
    if Value = 0 then begin
      Result.Right := 0;
      Result.Left := 0;
    end else
      if FBalance > 1 then begin
        Result.Left := Round(Value / FBalance);
        Result.Right := Value;
      end else begin
        Result.Right := Round(Value * FBalance);
        Result.Left := Value;
      end;

end;

function TMixerItem.SetVolumeEx(Step, Value: Integer): Boolean;
var
  Current: Integer;
begin
{$O-}
  Result := False;
  with GetRawVolume do
    Current := Round(Max(Left, Right) / $FFFF * 100);
  if Value = Current then
    Exit;
  Result := True;
  Step := Round(Abs(Current - Value) * Step / 25);
  Inc(Step);
  if Current < Value then begin
    Inc(Current, Step);
    if Current > Value then
      Current := Value;
  end else begin
    Dec(Current, Step);
    if Current < Value then
      Current := Value;
  end;
  SetRawVolume(VolumeToMixerVolume(Current));

end;

procedure TMixerItem.SetVolume(Value: Integer);
var
  V: TMixerVolume;
begin
  if Value > 100 then
    Value := 100
  else
    if Value < 0 then
      Value := 0;

  V := VolumeToMixerVolume(Value);
  with GetRawVolume do
    if (Left = V.Left) and (Right = V.Right) then
      Exit;
  SetRawVolume(V);

end;

function TMixerItem.GetVolume: Integer;
var
  V: TMixerVolume;
begin
  Result := -1;
  if GetVolumeCtrl <> nil then begin
    if moNoBalanceAutoUpdate in FMixerDev.FMixer.Options then
      V := GetRawVolume
    else
      V := UpdateBalance;
    with V do
      Result := Round(Max(Left, Right) / $FFFF * 100);
  end;

end;

function TMixerItem.GetDestType: TMixerLineType;
begin
  if FDestItem = nil then
    Result := FLineType
  else
    Result := FDestItem.FLineType;

end;

function TMixerItem.GetCount: Integer;
var
  I: Integer;
begin
  Result := 0;
  if not HasCtrl then
    Exit;
  for I := FCtrlIndex to FMixerDev.FCtrlCount -1 do 
    if FMixerDev.CtrlList[I].FParent = Self then
      Inc(Result)
    else
      Exit;

end;

function TMixerItem.GetCtrl(Index: Integer): TMixerCtrl;
begin
  Result := nil;
  if not HasCtrl then
    Exit;
  Result := FMixerDev.CtrlList[FCtrlIndex + Index];
  if Result.FParent <> Self then
    Result := nil;

end;

function TMixerItem.GetVolumeCtrl: TMixerCtrl;
begin
  Result := CtrlOfType([ctVolume]);

end;

function TMixerItem.GetMuteCtrl: TMixerCtrl;
begin
  Result := CtrlOfType([ctMute]);

end;

procedure TMixerItem.SetRawVolume(const Value: TMixerVolume);
var
  Control: TMixerCtrl;
//  V: TMixerVolume;
  L: Cardinal;
  V: array of TMixerControlDetailsUnsigned;
begin
  Control := GetVolumeCtrl;
  if Control = nil then
    Exit;

  L := GetDetailsLength(Control);
  if L = 0 then
    Exit;
  SetLength(V, L);
  if L > 2 then
    GetUnsigned(Control, V);
  V[0] := Value.Volume[0];
  if V[0].dwValue > $FFFF then
    V[0].dwValue := $FFFF;
  if L >= 2 then begin
    V[1] := Value.Volume[1];
    if V[1].dwValue > $FFFF then
      V[1].dwValue := $FFFF;
  end;
  SetUnsigned(Control, V);

end;

function TMixerItem.GetRawVolume: TMixerVolume;
var
  Control: TMixerCtrl;
  L: Cardinal;
  V: array of TMixerControlDetailsUnsigned;
begin
  ZeroMemory(@Result, SizeOf(Result));
  Control := GetVolumeCtrl;
  if Control = nil then
    Exit;
  L := GetDetailsLength(Control);
  if L = 0 then
    Exit;
  SetLength(V, L);
//      MixerItem.GetUnsigned(MixerCtrl, ValueUnsigned);
  GetUnsigned(Control, V);
  Result.Volume[0] := V[0];
  if L >= 2 then
    Result.Volume[1] := V[1];

end;

function TMixerItem.GetMute: Boolean;
var
  Control: TMixerCtrl;
  Mute: TMixerMute;
begin
  Result := False;
  Control := GetMuteCtrl;
  if Control = nil then
    Exit;
  GetBoolean(Control, Mute.Value);
  Result := Mute.ValueBool;

end;

procedure TMixerItem.SetMute(Value: Boolean);
var
  Control: TMixerCtrl;
  Mute: TMixerMute;
begin
  Control := GetMuteCtrl;
  if Control = nil then
    Exit;
  GetBoolean(Control, Mute.Value);
  if Mute.ValueBool = Value then
    Exit;
  if Value then
    Mute.ValueInt := 1
  else
    Mute.ValueInt := 0;
  SetBoolean(Control, Mute.Value);

end;

function TMixerItem.GetMultipleItems: TMixerMultipleItems;
begin
  if FMultipleItems = nil then
    InitMultipleItems;
  Result := FMultipleItems;

end;

procedure TMixerItem.InitMultipleItems;
var
  Control: TMixerCtrl;
  I: Integer;
begin
  if Assigned(FMultipleItems) then
    FreeAndNil(FMultipleItems);
  if not HasCtrl then
    Exit;
  for I := FCtrlIndex to FMixerDev.FCtrlCount -1 do begin
    Control := FMixerDev.CtrlList[I];
    if Control.FParent <> Self then
      Exit;
    if csMultiple in Control.Status then begin
      FMultipleItems := TMixerMultipleItems.Create(Self);
      FMultipleItems.Ctrl := Control;
      Exit;
    end;
  end;

end;

{== TMixer ==================================================================}

constructor TMixer.Create;
begin
  inherited;
  FAutoScan := True;
  FTarget := TMixerTarget.Create;
  FTarget.FControlType := [ctVolume, ctMute];
  FTarget.FLineType := [dtSpeakers, dtWaveIn, ltWaveOut, ltLine, ltSynthesizer, ltCompactDisk];

end;

destructor TMixer.Destroy;
begin
  Clear;
  FTarget.Free;
  if FInternalCallbackHandle <> HWND(nil) then
    DeallocateHWnd(FInternalCallbackHandle);
  inherited;

end;

{$IFNDEF NOCOMPONENT}
procedure TMixer.Loaded;
begin
  inherited;
  if not (csDesigning in ComponentState) then
    if FAutoScan then
      Scan;

end;
{$ENDIF}

procedure TMixer.Clear;
var
  I: Integer;
begin
  for I := 0 to High(DevList) do
    if Assigned(DevList[I]) then
      FreeAndNil(DevList[I]);
  SetLength(DevList, 0);

end;

function TMixer.GetCallbackWindow: HWND;
begin
  if FCallbackHandle <> HWND(nil) then begin
    Result := FCallbackHandle;
    if FInternalCallbackHandle <> HWND(nil) then begin
      DeallocateHwnd(FInternalCallbackHandle);
      FInternalCallbackHandle := HWND(nil);
    end;
  end else begin
    if FInternalCallbackHandle = HWND(nil) then
      FInternalCallbackHandle := AllocateHWnd(WndMethod);
    Result := FInternalCallbackHandle;
  end;

end;

procedure TMixer.WndMethod(var Message: TMessage);
begin
  with Message do
    case Msg of
      MM_MIXM_CONTROL_CHANGE: DoControlChange(wParam, lParam);
      MM_MIXM_LINE_CHANGE: DoLineChange(wParam, lParam);
    else
      Result := CallWindowProc(@DefWindowProc, FInternalCallbackHandle, Msg, wParam, lParam);
    end;

end;

procedure TMixer.DoControlChange(Handle: HMIXER; ID: Cardinal);
var
  Dev: TMixerDev;
  Item: TMixerItem;
  Control: TMixerCtrl;
begin
  if Assigned(FOnControlChange) then begin
    Dev := DevOfHandle(Handle);
    if Dev = nil then
      Exit;
    Control := Dev.CtrlOfControlID(ID);
    if Control = nil then
      Exit;
    Item := Control.Parent;
    if Item = nil then
      Exit;
    FOnControlChange(Self, Dev, Item, Control);
  end;

end;

procedure TMixer.DoLineChange(Handle: HMIXER; ID: Cardinal);
var
  Dev: TMixerDev;
  Item: TMixerItem;
begin
  if Assigned(FOnLineChange) then begin
    Dev := DevOfHandle(Handle);
    if Dev = nil then
      Exit;
    Item := Dev.ItemOfLineID(ID);
    if Item = nil then
      Exit;
    FOnLineChange(Self, Dev, Item);
  end;

end;

function TMixer.CreateMixerDev(Handle: HMIXER; const MixerCaps: TMixerCaps; Options: TMixerOptions): TMixerDev;
begin
  Result := TMixerDev.Create(Self, Handle, MixerCaps, Options);

end;

function TMixer.CreateMixerItem(AMixerDev: TMixerDev; Line: TMixerLine; DestItem: TMixerItem; DestNum: Cardinal; Options: TMixerOptions): TMixerItem;
begin
  Result := TMixerItem.Create(AMixerDev, Line, DestItem, DestNum, Options);

end;

function TMixer.CreateMixerCtrl(AMixerItem: TMixerItem; const Control: TMixerControl; Options: TMixerOptions): TMixerCtrl;
begin
  Result := TMixerCtrl.Create(Control, Options);
  Result.FParent := AMixerItem;

end;

function TMixer.Add(Handle: HMIXER; const MixerCaps: TMixerCaps; Options: TMixerOptions): TMixerDev;
var
  I: Integer;
begin
  Result := CreateMixerDev(Handle, MixerCaps, Options);
  I := GetCount;
  SetLength(DevList, I +1);
  DevList[I] := Result;

end;

function TMixer.GetCount: Integer;
begin
  Result := Length(DevList);

end;

function TMixer.GetMaster: TMixerItem;
begin
  Result := nil;
  if PrimaryDevice <> nil then
    Result := PrimaryDevice.ItemOfType(dtSpeakers);

end;

function TMixer.GetPrimaryDev: TMixerDev;
begin
  Result := nil;
  if GetCount > 0 then
    Result := DevList[0];

end;

function TMixer.DevOfHandle(Handle: HMIXER): TMixerDev;
var
  I: Integer;
begin
  for I := 0 to High(DevList) do begin
    Result := DevList[I];
    if Result.Handle = Handle then
      Exit;
  end;
  Result := nil;

end;

function TMixer.DevOfName(const Name: string): TMixerDev;
var
  I: Integer;
begin
  for I := 0 to High(DevList) do begin
    Result := DevList[I];
    if Result.Name = Name then
      Exit;
  end;
  Result := nil;

end;

function TMixer.GetItem(Index: Integer): TMixerDev;
begin
  Result := DevList[Index];

end;

function TMixer.GetMasterVolume: Integer;
begin
  Result := -1;
  if (GetPrimaryDev <> nil) and (GetPrimaryDev.ItemOfType(dtSpeakers) <> nil) then
    Result := GetPrimaryDev.ItemOfType(dtSpeakers).Volume;

end;

procedure TMixer.SetMasterVolume(Value: Integer);
begin
  if (GetPrimaryDev <> nil) and (GetPrimaryDev.ItemOfType(dtSpeakers) <> nil) then
    GetPrimaryDev.ItemOfType(dtSpeakers).Volume := Value;

end;

function TMixer.GetMasterMute: Boolean;
begin
  Result := False;
  if (GetPrimaryDev <> nil) and (GetPrimaryDev.ItemOfType(dtSpeakers) <> nil) then
    Result := GetPrimaryDev.ItemOfType(dtSpeakers).Mute;

end;

procedure TMixer.SetMasterMute(Value: Boolean);
begin
  if (GetPrimaryDev <> nil) and (GetPrimaryDev.ItemOfType(dtSpeakers) <> nil) then
    GetPrimaryDev.ItemOfType(dtSpeakers).Mute := Value;

end;

procedure TMixer.Scan;
var
  DestNum, MixerNum, MixerCount, LineNum, LineCount, ControlNum, ControlCount: Integer;
  CallbackWindowHandle: HWND;
  MixerCaps: TMixerCaps;
  Line: TMixerLine;
  DestItem: TMixerItem;
  LineCtrls: TMixerLineControls;
  Handle: HMIXER;
  MixerOpenF, LineInfoF: Cardinal;
  MixerDev: TMixerDev;
  MixerItem: TMixerItem;
  Controls: array of TMixerControl;
  AddItemCount: Integer;
  CtrlIndex: Integer;
begin
  // 既存のアイテムをクリア
  Clear;

  MixerOpenF := MIXER_OBJECTF_MIXER;
  CallBackWindowHandle := GetCallbackWindow;
  if CallBackWindowHandle <> HWND(nil) then
    MixerOpenF := MixerOpenF or CALLBACK_WINDOW;

  // ミキサデバイス取得
  MixerCount := mixerGetNumDevs;
  if MixerCount <= 0 then
    Exit;
  for MixerNum := 0 to MixerCount -1 do begin
    // ミキサデバイス情報取得
    ZeroMemory(@MixerCaps, SizeOf(MixerCaps));
    if not MMResultIs(mixerGetDevCaps(MixerNum, @MixerCaps, SizeOf(MixerCaps))) then
      Continue;

    // ミキサオープン
    if not MMResultIs(mixerOpen(@Handle, MixerNum, CallBackWindowHandle, 0, MixerOpenF)) then
      Continue;

    // ミキサデバイスを追加
    MixerDev := Add(Handle, MixerCaps, FOptions);

    // 接続先全て
    for DestNum := 0 to MixerCaps.cDestinations -1 do begin
      ZeroMemory(@Line, SizeOf(Line));
      Line.cbStruct := SizeOf(Line);
      Line.dwDestination := DestNum;

      // 接続先ライン情報取得
      if not MMResultIs(mixerGetLineInfo(Handle, @Line, MIXER_GETLINEINFOF_DESTINATION or MIXER_OBJECTF_HMIXER)) then
        Break;

      // ライン数
      LineCount := Line.cConnections;

      // 接続先ターゲットタイプチェック
      if not (MixerGetLineType(Line.dwComponentType) in FTarget.FLineType) then
        Continue;

      DestItem := nil;
      AddItemCount := 0;

      // ライン全て + Destコントロール
      for LineNum := -1 to LineCount -1 do begin
        ZeroMemory(@Line, SizeOf(Line));
        ZeroMemory(@LineCtrls, SizeOf(LineCtrls));
        Line.cbStruct := SizeOf(Line);
        Line.dwDestination := DestNum;
        Line.dwSource := LineNum;

        // LineNum=-1はDestinationLine
        if LineNum < 0 then begin
          LineInfoF := MIXER_GETLINEINFOF_DESTINATION or MIXER_OBJECTF_HMIXER;
          Line.dwSource := 0;
        end else
          LineInfoF := MIXER_GETLINEINFOF_SOURCE or MIXER_OBJECTF_HMIXER;

        // ライン情報取得
        if not MMResultIs(mixerGetLineInfo(Handle, @Line, LineInfoF)) then
          Continue;

        // ラインターゲットチェック
        if not (MixerGetLineType(Line.dwComponentType) in FTarget.FLineType) then
          Continue;

        // コントロール数
        ControlCount := Line.cControls;

        // DestinationLine以外
        if LineNum >= 0 then
          // コントロールを所有していないラインは無効(EnableInvalidItem)
          if (not FEnableInvalidItem) and (ControlCount = 0) then
            Continue;

        // アイテム（ライン）追加
        MixerItem := MixerDev.Add(Line, DestItem, DestNum, FOptions);

        if LineNum < 0 then
          DestItem := MixerItem; // DestinationLineを保持

        LineCtrls.cbStruct := SizeOf(LineCtrls);
        LineCtrls.dwLineID := Line.dwLineID;
        LineCtrls.cControls := ControlCount;
        LineCtrls.cbmxctrl := SizeOf(TMixerControl);

        if ControlCount > 0 then begin // コントロールが存在すれば

          // 動的配列サイズをコントロール数に合わせて変更
          SetLength(Controls, ControlCount);

          // 初期化
          ZeroMemory(@Controls[0], SizeOf(Controls));
          LineCtrls.pamxctrl := @Controls[0];
          for ControlNum := 0 to ControlCount -1 do
            Controls[ControlNum].cbStruct := SizeOf(TMixerControl);

          // 全てのコントロールを取得
          if not MMResultIs(mixerGetLineControls(Handle, @LineCtrls, MIXER_GETLINECONTROLSF_ALL or MIXER_OBJECTF_HMIXER)) then
            Continue;

          for ControlNum := 0 to ControlCount -1 do
            with Controls[ControlNum] do begin

              // コントロールターゲットチェック
              if not (MixerGetControlType(dwControlType) in FTarget.FControlType) then
                Continue;

              if Controls[ControlNum].dwControlType = MIXERCONTROL_CONTROLTYPE_MUTE then
                with Controls[ControlNum] do
                  fdwControl := fdwControl or MIXERCONTROL_CONTROLF_UNIFORM;

              CtrlIndex := MixerDev.AddCtrl(Controls[ControlNum], FOptions, MixerItem);
              if MixerItem.FCtrlIndex = -1 then
                MixerItem.FCtrlIndex := CtrlIndex;

            end;
        end;

        if not MixerItem.IsDestination then
          // ターゲットコントロールが存在しないアイテムは削除
          if (not FEnableInvalidItem) and (not MixerItem.HasCtrl) then begin
            MixerDev.RemoveItem(MixerItem);
          end else begin
            Inc(AddItemCount);
          end;

      end;

      // ターゲットコントロールが存在しない、かつ、接続ソースが無いDestinationラインを削除
      if not FEnableInvalidItem then
        if Assigned(DestItem) and (not DestItem.HasCtrl) and (AddItemCount = 0) then
          MixerDev.RemoveItem(DestItem);

    end;
  end;

end;

{==============================================================================}

{$IFNDEF NOCOMPONENT}
procedure Register;
begin
  RegisterComponents('Samples', [TMixer]);

end;
{$ENDIF}

end.
