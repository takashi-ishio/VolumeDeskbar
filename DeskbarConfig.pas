unit DeskbarConfig;

interface

uses
    Graphics, Classes, Windows, Menus, Math, IniFiles;

type
    TDeskbarConfig = class
    private
        FMinWidth: Integer;

        FBackColor: TColor;
        FBarColor: TColor;
        FFrameColor: TColor;
        FGradationColor: TColor;
        FEnableGradation: Boolean;

        FDirectory: string;
        FBeepOnChange: Boolean;
        FDoubleClickMute: Boolean;
        FControlTarget: Integer;
        FTargetDevice: string;
        FLanguage: Integer;
        FWheelChange: Integer;
        FOrientation: Integer;
        FIgnoreLeftClick: boolean;
        FShowPopupHint: boolean;

        FFrameHeight: integer;
        FDeskbarHeight: integer;

        FHookMouse: boolean;

        FEnableHotkey: boolean;
        FVolumeUpKey: TShortCut;
        FVolumeDownKey: TShortCut;
        FMuteKey: TShortCut;
        FHotkeyChange: integer;

        FTransparentBackground: boolean;
        FTransparentFrame: boolean;

    private
        procedure EnforceConstraint;

    public
        constructor Create;

        procedure ReadIniFile(dir: string);
        procedure WriteIniFile;
        property Directory: string read FDirectory write FDirectory;

        property MinWidth: Integer read FMinWidth write FMinWidth;
        property BackColor: TColor read FBackColor write FBackColor;
        property BarColor: TColor read FBarColor write FBarColor;
        property FrameColor: TColor read FFrameColor write FFrameColor;
        property BeepOnChange: Boolean read FBeepOnChange write FBeepOnChange;
        property DoubleClickMute: Boolean read FDoubleClickMute write FDoubleClickMute;
        property ControlTarget: Integer read FControlTarget write FControlTarget;
        property Language: integer read FLanguage write FLanguage;
        property WheelChange: Integer read FWheelChange write FWheelChange;
        property TargetDevice: string read FTargetDevice write FTargetDevice;
        property Orientation: Integer read FOrientation write FOrientation;
        property IgnoreLeftClick: boolean read FIgnoreLeftClick write FIgnoreLeftClick;
        property ShowPopupHint: boolean read FShowPopupHint write FShowPopupHint;
        property FrameHeight: integer read FFrameHeight write FFrameHeight;
        property HookMouse: boolean read FHookMouse write FHookMouse;
        property EnableHotkey: boolean read FEnableHotkey write FEnableHotkey;
        property VolumeUpKey: TShortcut read FVolumeUpKey write FVolumeUpKey;
        property VolumeDownKey: TShortcut read FVolumeDownKey write FVolumeDownKey;
        property MuteKey: TShortcut read FMuteKey write FMuteKey;
        property HotkeyChange: integer read FHotkeyChange write FHotkeyChange;
        property GradationColor: TColor read FGradationColor write FGradationColor;
        property EnableGradation: Boolean read FEnableGradation write FEnableGradation;
        property DeskbarHeight: integer read FDeskbarHeight write FDeskbarHeight;
        property TransparentBackground: Boolean read FTransparentBackground write FTransparentBackground;
        property TransparentFrame: Boolean read FTransparentFrame write FTransparentFrame;
    end;


const
    CONTROL_TARGET_MASTER = 0;
    CONTROL_TARGET_WAVE = 1;
    CONTROL_TARGET_BOTH = 2;
    MAX_CONTROL_TARGET = 2;

    SHOW_DESKBAR_ORIENTATION = 0;
    SHOW_ALWAYS_HORIZONTAL = 1;


implementation


const
    INI_FILENAME = 'VolumeDeskbar.ini';

    MINIMUM_WIDTH = 16;
    DEFAULT_MIN_WIDTH = 80;
    DEFAULT_MAX_WIDTH = 400;
    DEFAULT_HEIGHT = 16;
    DEFAULT_FRAME_HEIGHT = 3;
    DEFAULT_BACK_COLOR = 'clBlack';
    DEFAULT_FRAME_COLOR = 'clWhite';
    DEFAULT_BAR_COLOR = 'clLime';
    DEFAULT_GRADATION_COLOR = 'clBlue';

    KEY_GENERAL = 'General';
//    KEY_MAX_WIDTH = 'MaxWidth';
    KEY_MIN_WIDTH = 'MinWidth';

    KEY_FRAME_COLOR = 'FrameColor';
    KEY_BACK_COLOR = 'BackColor';
    KEY_BAR_COLOR = 'BarColor';
    KEY_GRADATION_COLOR = 'GradationColor';

    KEY_ENABLE_GRADATION = 'EnableGradation';
    KEY_FRAME_HEIGHT = 'FrameHeight';

    KEY_BEEP_ON_CHANGE = 'BeepOnChange';
    KEY_DOUBLE_CLICK_MUTE = 'DoubleClickMute';
    KEY_CONTROL_TARGET = 'ControlTarget';
    KEY_LANGUAGE = 'Language';
    KEY_WHEELCHANGE = 'Wheel';
    KEY_TARGET_DEVICE = 'TargetDevice';
    KEY_ORIENTATION = 'Orientation';
    KEY_IGNORE_LEFT_CLICK = 'IgnoreLeftClick';
    KEY_POPUP_HINT = 'ShowPopupHint';
    KEY_SHOW_WITHOUT_FRAME = 'ShowWithoutFrame';
    KEY_HOOK_MOUSE = 'HookMouse';
    KEY_HOTKEY = 'Hotkey';
    KEY_HOTKEY_UP = 'HotkeyUp';
    KEY_HOTKEY_DOWN = 'HotkeyDown';
    KEY_HOTKEY_MUTE  = 'HotkeyMute';
    KEY_HOTKEY_CHANGE = 'HotkeyChange';
    KEY_DESKBAR_HEIGHT = 'DeskbarHeight';
    KEY_TRANSPARENT_FRAME = 'TransparentFrame';
    KEY_TRANSPARENT_BACKGROUND = 'TransparentBackground';

    LANG_ENGLISH = 0;
    LANG_JAPANESE = 1;
    MAX_LANGUAGES = 1;

    MAXIMUM_HEIGHT = 20;
    MINIMUM_HEIGHT = 6;

    MIN_WHEEL_CHANGE = 0;
    MAX_WHEEL_CHANGE = 25;

    MAX_ORIENTATION_INDEX = 1;


constructor TDeskbarConfig.Create;
begin
end;

function getDefaultLanguage: integer;
begin
    if GetUserDefaultLCID() = 1041 then Result := LANG_JAPANESE
    else Result := LANG_ENGLISH;
end;

procedure TDeskbarConfig.EnforceConstraint;
begin
    if (FMinWidth < MINIMUM_WIDTH) then FMinWidth := MINIMUM_WIDTH;
    if FVolumeUpKey = 0 then FVolumeUpKey := TextToShortcut('Ctrl+Alt+Up');
    if FVolumeDownKey = 0 then FVolumeDownKey := TextToShortcut('Ctrl+Alt+Down');
    if (FControlTarget > MAX_CONTROL_TARGET) or (FControlTarget < 0) then FControlTarget := 0;
    if (FLanguage > MAX_LANGUAGES) or (FLanguage < 0) then FLanguage := LANG_ENGLISH;
    if FWheelChange < MIN_WHEEL_CHANGE then FWheelChange := MIN_WHEEL_CHANGE;
    if FWheelChange > MAX_WHEEL_CHANGE then FWheelChange := MAX_WHEEL_CHANGE;
    if (FOrientation > MAX_ORIENTATION_INDEX) or (FOrientation < 0) then FOrientation := 0;
    if FDeskbarHeight > MAXIMUM_HEIGHT then FDeskbarHeight := MAXIMUM_HEIGHT;
    if FDeskbarHeight < MINIMUM_HEIGHT then FDeskbarHeight := MINIMUM_HEIGHT;
    if FFrameHeight * 2 >= FDeskbarHeight then FFrameHeight := ((FDeskbarHeight+1) div 2) - 1;
    if FFrameHeight < 0 then FFrameHeight := 0;
end;

procedure TDeskbarConfig.ReadIniFile(dir: string);
var
    ini: TIniFile;
    ShowWithoutFrame: boolean;

begin
    FDirectory := dir;
    ini := TIniFile.Create(FDirectory + INI_FILENAME);
    try
        FMinWidth := ini.ReadInteger(KEY_GENERAL, KEY_MIN_WIDTH, DEFAULT_MIN_WIDTH);
        FBackColor  := StringToColor(ini.ReadString(KEY_GENERAL, KEY_BACK_COLOR,  DEFAULT_BACK_COLOR));
        FBarColor   := StringToColor(ini.ReadString(KEY_GENERAL, KEY_BAR_COLOR,   DEFAULT_BAR_COLOR));
        FFrameColor := StringToColor(ini.ReadString(KEY_GENERAL, KEY_FRAME_COLOR, DEFAULT_FRAME_COLOR));
        FGradationColor := StringToColor(ini.ReadString(KEY_GENERAL, KEY_GRADATION_COLOR, DEFAULT_GRADATION_COLOR));
        FEnableGradation := ini.ReadBool(KEY_GENERAL, KEY_ENABLE_GRADATION, false);
        FDeskbarHeight := ini.ReadInteger(KEY_GENERAL, KEY_DESKBAR_HEIGHT, DEFAULT_HEIGHT);
        FBeepOnChange := ini.ReadBool(KEY_GENERAL, KEY_BEEP_ON_CHANGE, false);
        FDoubleClickMute := ini.ReadBool(KEY_GENERAL, KEY_DOUBLE_CLICK_MUTE, false);
        FControlTarget := ini.ReadInteger(KEY_GENERAL, KEY_CONTROL_TARGET, 0);
        FLanguage := ini.ReadInteger(KEY_GENERAL, KEY_LANGUAGE, getDefaultLanguage);
        FWheelChange := ini.ReadInteger(KEY_GENERAL, KEY_WHEELCHANGE, 1);
        FTargetDevice := ini.ReadString(KEY_GENERAL, KEY_TARGET_DEVICE, '');
        FOrientation := ini.ReadInteger(KEY_GENERAL, KEY_ORIENTATION, 0);
        FIgnoreLeftClick := ini.ReadBool(KEY_GENERAL, KEY_IGNORE_LEFT_CLICK, false);
        FShowPopupHint := ini.ReadBool(KEY_GENERAL, KEY_POPUP_HINT, true);

        ShowWithoutFrame := ini.ReadBool(KEY_GENERAL, KEY_SHOW_WITHOUT_FRAME, false);
        FFrameHeight := ini.ReadInteger(KEY_GENERAL, KEY_FRAME_HEIGHT, IfThen(ShowWithoutFrame, 0, DEFAULT_FRAME_HEIGHT));
        FHookMouse := ini.ReadBool(KEY_GENERAL, KEY_HOOK_MOUSE, false);

        FEnableHotkey := ini.ReadBool(KEY_GENERAL, KEY_HOTKEY, false);
        FHotkeyChange := ini.ReadInteger(KEY_GENERAL, KEY_HOTKEY_CHANGE, 5);
        FVolumeUpKey := ini.ReadInteger(KEY_GENERAL, KEY_HOTKEY_UP, 0);
        FVolumeDownKey := ini.ReadInteger(KEY_GENERAL, KEY_HOTKEY_DOWN, 0);
        FMuteKey := ini.ReadInteger(KEY_GENERAL, KEY_HOTKEY_MUTE, 0);

        FTransparentBackground := ini.ReadBool(KEY_GENERAL, KEY_TRANSPARENT_BACKGROUND, false);
        FTransparentFrame := ini.ReadBool(KEY_GENERAL, KEY_TRANSPARENT_FRAME, false);

        EnforceConstraint;
    finally
        ini.Free;
   end;
end;

procedure TDeskbarConfig.WriteIniFile;
var
    ini: TIniFile;
begin
    ini := TIniFile.Create(FDirectory + INI_FILENAME);
    try
        EnforceConstraint;

        ini.WriteInteger(KEY_GENERAL, KEY_MIN_WIDTH, FMinWidth);
        ini.WriteInteger(KEY_GENERAL, KEY_DESKBAR_HEIGHT, FDeskbarHeight);
        ini.WriteInteger(KEY_GENERAL, KEY_FRAME_HEIGHT, FFrameHeight);
        ini.WriteString(KEY_GENERAL, KEY_BACK_COLOR, ColorToString(FBackColor));
        ini.WriteString(KEY_GENERAL, KEY_BAR_COLOR, ColorToString(FBarColor));
        ini.WriteString(KEY_GENERAL, KEY_FRAME_COLOR, ColorToString(FFrameColor));
        ini.WriteString(KEY_GENERAL, KEY_GRADATION_COLOR, ColorToString(FGradationColor));
        ini.WriteBool(KEY_GENERAL, KEY_ENABLE_GRADATION, FEnableGradation);
        ini.WriteBool(KEY_GENERAL, KEY_BEEP_ON_CHANGE, FBeepOnChange);
        ini.WriteBool(KEY_GENERAL, KEY_DOUBLE_CLICK_MUTE, FDoubleClickMute);
        ini.WriteInteger(KEY_GENERAL, KEY_CONTROL_TARGET, FControlTarget);
        ini.WriteInteger(KEY_GENERAL, KEY_LANGUAGE, FLanguage);
        ini.WriteInteger(KEY_GENERAL, KEY_WHEELCHANGE, FWheelChange);
        ini.WriteString(KEY_GENERAL, KEY_TARGET_DEVICE, FTargetDevice);
        ini.WriteInteger(KEY_GENERAL, KEY_ORIENTATION, FOrientation);
        ini.WriteBool(KEY_GENERAL, KEY_IGNORE_LEFT_CLICK, FIgnoreLeftClick);
        ini.WriteBool(KEY_GENERAL, KEY_POPUP_HINT, FShowPopupHint);
        ini.WriteBool(KEY_GENERAL, KEY_HOOK_MOUSE, FHookMouse);
        ini.WriteBool(KEY_GENERAL, KEY_HOTKEY, FEnableHotkey);
        ini.WriteInteger(KEY_GENERAL, KEY_HOTKEY_CHANGE, FHotkeyChange);
        ini.WriteInteger(KEY_GENERAL, KEY_HOTKEY_UP, FVolumeUpKey);
        ini.WriteInteger(KEY_GENERAL, KEY_HOTKEY_DOWN, FVolumeDownKey);
        ini.WriteInteger(KEY_GENERAL, KEY_HOTKEY_MUTE, FMuteKey);
        ini.WriteBool(KEY_GENERAL, KEY_TRANSPARENT_BACKGROUND, FTransparentBackground);
        ini.WriteBool(KEY_GENERAL, KEY_TRANSPARENT_FRAME, FTransparentFrame);

        // ShowWithoutFrame = TRUE ‚Í FFrameHeight = 0 ‚Æ‚·‚é‚±‚Æ‚Å‚¢‚¿‚¨‚¤‚ÌŒÝŠ·«‚ð•Û‚Â
        ini.WriteBool(KEY_GENERAL, KEY_SHOW_WITHOUT_FRAME, (FFrameHeight = 0));

    finally
        ini.UpdateFile;
    end;
end;

end.
