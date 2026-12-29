unit frmConfig;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, ExtCtrls, ComCtrls, CommCtrl,
  DeskbarConfig;

type

  TOnConfig = procedure of object;

  TConfigDialog = class(TForm)
    cmdOK: TButton;
    cmdCancel: TButton;
    CopyrightLabel: TLabel;
    PageControl1: TPageControl;
    TabSheet1: TTabSheet;
    LanguageGroupBox: TGroupBox;
    LanguageLabel: TLabel;
    LanguageList: TComboBox;
    TabSheet2: TTabSheet;
    TargetGroupBox: TGroupBox;
    ControlTargetLabel: TLabel;
    TargetDeviceLabel: TLabel;
    ControlTargetList: TComboBox;
    TargetDeviceList: TComboBox;
    MouseOperationGroupBox: TGroupBox;
    DoubleClickMuteCheck: TCheckBox;
    WheelUpDown: TUpDown;
    WheelEdit: TEdit;
    WheelLabel: TLabel;
    BeepOnChangeCheck: TCheckBox;
    IgnoreSingleClickCheck: TCheckBox;
    HookMouseCheck: TCheckBox;
    VersionLabel: TLabel;
    TabSheet3: TTabSheet;
    HotkeyGroupbox: TGroupBox;
    HotkeysCheck: TCheckBox;
    VolumeUpKey: THotKey;
    HotkeyChangeLabel: TLabel;
    Edit1: TEdit;
    HotkeyVolumeUpdown: TUpDown;
    HotkeyUpLabel: TLabel;
    VolumeDownKey: THotKey;
    HotkeyDownLabel: TLabel;
    TabSheet4: TTabSheet;
    ColorGroupBox: TGroupBox;
    VolumeColorLabel: TLabel;
    BarColorBox: TColorBox;
    GradationColorBox: TColorBox;
    BackColorBox: TColorBox;
    FrameColorBox: TColorBox;
    FrameColorLabel: TLabel;
    BackColorLabel: TLabel;
    EnableGradationBox: TCheckBox;
    TabSheet5: TTabSheet;
    AppearanceGroupBox: TGroupBox;
    OrientationLabel: TLabel;
    OrientationBox: TComboBox;
    ShowPopupHintBox: TCheckBox;
    SizeGroupBox: TGroupBox;
    DeskbarHeightLabel: TLabel;
    MinimumWidthLabel: TLabel;
    FrameHeightLabel: TLabel;
    DeskbarHeightEdit: TEdit;
    DeskbarHeight: TUpDown;
    FrameHeightEdit: TEdit;
    FrameHeight: TUpDown;
    MinWidthEdit: TEdit;
    MinWidth: TUpDown;
    TransparentBackground: TCheckBox;
    TransparentFrame: TCheckBox;
    MuteKey: THotKey;
    HotkeyMuteLabel: TLabel;
    procedure cmdOKClick(Sender: TObject);
    procedure cmdCancelClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  private
    { Private éŒ¾ }
    FConfig: TDeskbarConfig;
    FOnConfig: TOnConfig;

    procedure applyLanguage(lang: integer);
  public
    { Public éŒ¾ }
    procedure Execute(config: TDeskbarConfig; deviceList: TStrings);
    property OnConfig: TOnConfig read FOnConfig write FOnConfig;
  end;


implementation

uses
    TextResource, Hotkey;

const
    TARGET_DEFAULT = 0;

{$R *.dfm}


procedure TConfigDialog.applyLanguage(lang: integer);
begin
    PageControl1.Pages[PAGE_COLOR].Caption := CONFIG_STRINGS[IDX_CONFIG_COLOR_AND_SIZE][lang];
    VolumeColorLabel.Caption := CONFIG_STRINGS[IDX_CONFIG_VOLUME_BAR_COLOR][lang];
    ColorGroupBox.Caption := CONFIG_STRINGS[IDX_CONFIG_COLOR_GROUP][lang];
    BackColorLabel.Caption := CONFIG_STRINGS[IDX_CONFIG_VOLUME_BACK_COLOR][lang];
    FrameColorLabel.Caption := CONFIG_STRINGS[IDX_CONFIG_VOLUME_FRAME_COLOR][lang];
    EnableGradationBox.Caption := CONFIG_STRINGS[IDX_CONFIG_GRADATION][lang];
    SizeGroupBox.Caption := CONFIG_STRINGS[IDX_CONFIG_SIZE_GROUP][lang];
    FrameHeightLabel.Caption := CONFIG_STRINGS[IDX_CONFIG_FRAME_HEIGHT][lang];
    DeskbarHeightLabel.Caption := CONFIG_STRINGS[IDX_CONFIG_DESKBAR_HEIGHT][lang];
    MinimumWidthLabel.Caption := CONFIG_STRINGS[IDX_CONFIG_MINIMUM_WIDTH][lang];

    PageControl1.Pages[PAGE_APPEARANCE].Caption := CONFIG_STRINGS[IDX_CONFIG_APPEARANCE_PAGE][lang];
    AppearanceGroupBox.Caption := CONFIG_STRINGS[IDX_CONFIG_APPEARANCE_GROUP][lang];
    OrientationLabel.Caption := CONFIG_STRINGS[IDX_CONFIG_ORIENTATION][lang];
    OrientationBox.Items[0] := CONFIG_STRINGS[IDX_CONFIG_ORIENTATION_ITEM0][lang];
    OrientationBox.Items[1] := CONFIG_STRINGS[IDX_CONFIG_ORIENTATION_ITEM1][lang];
    ShowPopupHintBox.Caption := CONFIG_STRINGS[IDX_CONFIG_POPUP_HINT][lang];

    PageControl1.Pages[PAGE_VOLUME].Caption := CONFIG_STRINGS[IDX_CONFIG_CONTROL_PAGE][lang];
    MouseOperationGroupBox.Caption := CONFIG_STRINGS[IDX_CONFIG_MOUSE_OPERATION_GROUP_BOX][lang];
    TargetGroupBox.Caption := CONFIG_STRINGS[IDX_CONFIG_TARGET_GROUP_BOX][lang];
    ControlTargetLabel.Caption := CONFIG_STRINGS[IDX_CONFIG_TARGET][lang];
    ControlTargetList.Items[0] := CONFIG_STRINGS[IDX_CONFIG_MASTER_VOLUME][lang];
    ControlTargetList.Items[1] := CONFIG_STRINGS[IDX_CONFIG_WAVE][lang];
    ControlTargetList.Items[2] := CONFIG_STRINGS[IDX_CONFIG_BOTH][lang];
    IgnoreSingleClickCheck.Caption := CONFIG_STRINGS[IDX_CONFIG_IGNORE_SINGLE_CLICK][lang];
    BeepOnChangeCHeck.Caption := CONFIG_STRINGS[IDX_CONFIG_BEEP][lang];
    DoubleClickMuteCheck.Caption := CONFIG_STRINGS[IDX_CONFIG_MUTE][lang];
    WheelLabel.Caption := CONFIG_STRINGS[IDX_CONFIG_WHEEL][lang];
    TargetDeviceLabel.Caption := CONFIG_STRINGS[IDX_CONFIG_TARGET_DEVICE][lang];
    cmdOK.Caption := CONFIG_STRINGS[IDX_CONFIG_OK][lang];
    cmdCancel.Caption := CONFIG_STRINGS[IDX_CONFIG_CANCEL][lang];
    HookMouseCheck.Caption := CONFIG_STRINGS[IDX_CONFIG_MOUSE_HOOK][lang];

    PageControl1.Pages[PAGE_HOTKEY].Caption := CONFIG_STRINGS[IDX_CONFIG_HOTKEY_PAGE][lang];
    HotkeyGroupbox.Caption := CONFIG_STRINGS[IDX_CONFIG_HOTKEY_GROUPBOX][lang];
    HotkeysCheck.Caption := CONFIG_STRINGS[IDX_CONFIG_ENABLE_HOTKEY][lang];
    HotkeyChangeLabel.Caption := CONFIG_STRINGS[IDX_CONFIG_HOTKEY_CHANGE][lang];
    HotkeyUpLabel.Caption := CONFIG_STRINGS[IDX_CONFIG_HOTKEY_UP][lang];
    HotkeyDownLabel.Caption := CONFIG_STRINGS[IDX_CONFIG_HOTKEY_DOWN][lang];
    HotkeyMuteLabel.Caption := CONFIG_STRINGS[IDX_CONFIG_HOTKEY_MUTE][lang];

    PageControl1.Pages[PAGE_LANGUAGE].Caption := CONFIG_STRINGS[IDX_CONFIG_LANGUAGE_GROUP][lang];
    LanguageGroupBox.Caption := CONFIG_STRINGS[IDX_CONFIG_LANGUAGE_GROUP][lang];
    LanguageLabel.Caption := CONFIG_STRINGS[IDX_CONFIG_LANGUAGE][lang];
    LanguageList.Items[0] := CONFIG_STRINGS[IDX_CONFIG_ENGLISH][lang];
    LanguageList.Items[1] := CONFIG_STRINGS[IDX_CONFIG_JAPANESE][lang];

    TransparentBackground.Caption := CONFIG_STRINGS[IDX_CONFIG_TRANSPARENT_BACKGROUND][lang];
    TransparentFrame.Caption := CONFIG_STRINGS[IDX_CONFIG_TRANSPARENT_FRAME][lang];

    TargetDeviceList.Clear;
    TargetDeviceList.Items.Add(CONFIG_STRINGS[IDX_CONFIG_TARGET_DEVICE_DEFAULT][lang]);
end;

procedure TConfigDialog.Execute(config: TDeskbarConfig; deviceList: TStrings);
begin
    if not self.Visible then begin

        VersionLabel.Caption := VERSION_STRING;
        CopyrightLabel.Caption := COPYRIGHT_STRING;

        CopyrightLabel.Top := VersionLabel.Top + VersionLabel.Height;

        FConfig := config;

        applyLanguage(config.Language);
        TargetDeviceList.Items.AddStrings(deviceList);

        BackColorBox.Selected := config.BackColor;
        BarColorBox.Selected := config.BarColor;
        FrameColorBox.Selected := config.FrameColor;
        //MaxWidth.Position := config.MaxWidth;
        MinWidth.Position := config.MinWidth;
        //MaxWidthEdit.Text := IntToStr(MaxWidth.Position);
        MinWidthEdit.Text := IntToStr(MinWidth.Position);
        BeepOnChangeCheck.Checked := config.BeepOnCHange;
        DoubleClickMuteCheck.Checked := config.DoubleClickMute;
        ControlTargetList.ItemIndex := config.ControlTarget;
        LanguageList.ItemIndex := config.Language;
        WheelUpDown.Position := config.WheelChange;
        IgnoreSingleClickCheck.Checked := FConfig.IgnoreLeftClick;
        OrientationBox.ItemIndex := FConfig.Orientation;
        ShowPopupHintBox.Checked := FConfig.ShowPopupHint;
        HookMouseCheck.Checked := FConfig.HookMouse;
        HotkeysCheck.Checked := FConfig.EnableHotkey;
        HotkeyVolumeUpdown.Position := FConfig.HotkeyChange;
        FrameHeight.Position := FConfig.FrameHeight;
        EnableGradationBox.Checked := FConfig.EnableGradation;
        GradationColorBox.Selected := FConfig.GradationColor;
        DeskbarHeight.Position := FConfig.DeskbarHeight;
        TransparentBackground.Checked := FConfig.TransparentBackground;
        TransparentFrame.Checked := FConfig.TransparentFrame;

        VolumeUpKey.HotKey := FConfig.VolumeUpKey;
        VolumeDownKey.HotKey := FConfig.VolumeDownKey;
        MuteKey.HotKey := FConfig.MuteKey;


        if TargetDeviceList.Items.IndexOf(config.TargetDevice) >= 0 then
            TargetDeviceList.ItemIndex := TargetDeviceList.Items.IndexOf(config.TargetDevice)
        else
            TargetDeviceList.ItemIndex := 0;

        Show;

    end else begin

        BringToFront;

    end;
end;

procedure TConfigDialog.FormClose(Sender: TObject; var Action: TCloseAction);
begin
    Action := caFree;
end;

procedure TConfigDialog.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
var
  control: TWinControl;
begin
  if Key = VK_TAB then begin
      control := self.FindNextControl(self.ActiveControl, not (ssShift in Shift), true, false);
      if control <> nil then control.SetFocus;
  end;
end;

procedure TConfigDialog.cmdOKClick(Sender: TObject);
begin

    FConfig.BackColor := BackColorBox.Selected;
    FConfig.BarColor := BarColorBox.Selected;
    FConfig.FrameColor := FrameColorBox.Selected;
    FConfig.BeepOnCHange := BeepOnChangeCheck.Checked;
    FConfig.DoubleClickMute := DoubleClickMuteCheck.Checked;
    FConfig.ControlTarget := ControlTargetLIst.ItemIndex;
    FConfig.Orientation := OrientationBox.ItemIndex;
    FConfig.Language := LanguageList.ItemIndex;
    FConfig.WheelChange := WheelUpDown.Position;
    FConfig.FrameHeight := FrameHeight.Position;
    FConfig.EnableGradation := EnableGradationBox.Checked;
    FConfig.GradationColor := GradationColorBox.Selected;
    FConfig.DeskbarHeight := DeskbarHeight.Position;
    FConfig.MinWidth := MinWidth.Position;
    FConfig.IgnoreLeftClick := IgnoreSingleClickCheck.Checked;
    FConfig.ShowPopupHint := ShowPopupHintBox.Checked;
    FConfig.HookMouse := HookMouseCheck.Checked;
    FConfig.EnableHotkey := HotkeysCheck.Checked;
    FConfig.HotkeyChange := HotkeyVolumeUpdown.Position;
    FConfig.VolumeUpKey := VolumeUpKey.HotKey;
    FConfig.VolumeDownKey := VolumeDownKey.HotKey;
    FConfig.MuteKey := MuteKey.HotKey;
    FConfig.TransparentBackground := TransparentBackground.Checked;
    FConfig.TransparentFrame := TransparentFrame.Checked;

    if TargetDeviceList.ItemIndex = 0 then Fconfig.TargetDevice := ''
    else Fconfig.TargetDevice := TargetDeviceList.Text;

    FConfig.WriteIniFile;

    Close;
    if Assigned(OnConfig) then OnConfig;
end;

procedure TConfigDialog.cmdCancelClick(Sender: TObject);
begin
    Close;
end;



end.
