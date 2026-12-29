unit DelphiBandForm;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ExtCtrls, StdCtrls, ComCtrls,  Buttons, Menus, ToolWin, IniFiles, ShellAPI,
  MMSystem,
  Mixers, // TMixer
  frmConfig, DeskbarConfig, TextResource,
  Hotkey,
  Uxtheme,
  SoundVolume,
  OSVersion,
  shdocvw_tlb; // shdocvw.dll (TWebBrowser)


{  const
  DBT_QUERYCHANGECONFIG       = $0017;
  DBT_CONFIGCHANGED           = $0018;
  DBT_CONFIGCHANGECANCELED    = $0019;
  DBT_DEVICEARRIVAL           = $8000;
  DBT_DEVICEQUERYREMOVE       = $8001;
  DBT_DEVICEQUERYREMOVEFAILED = $8002;
  DBT_DEVICEREMOVEPENDING     = $8003;
  DBT_DEVICEREMOVECOMPLETE    = $8004;
  DBT_DEVICETYPESPECIFIC      = $8005;
  DBT_USERDEFINED             = $FFFF;
}
type

  TOnBandInfoUpdated = procedure of object;
  TOnVolumeChange = procedure (Sender: TObject) of object;

  TMouseDownPosition = record
    Active: boolean;
    X: Integer;
    Y: Integer;
  end;

  TVolumeBandForm = class;

  TVolumePanel = Class(TPanel)
  private
    FPos: Integer;
    FVertical: boolean;
    FDragging: boolean;
    FOnVolumeChange: TOnVolumeChange;
    FMute: boolean;
    FMuteBitmap: TBitmap;
    FMuteBitmapVertical: TBitmap;
    FHintWindow: THintWindow;
    FBandForm: TVolumeBandForm;
    FTimer: TTimer;
    FButtonDown: TMouseDownPosition;
    FThemeAvailable: boolean;

    procedure NewPos(x: integer);
    procedure NewPosVertical(y: integer);
    function getPosForHint: TRect;
    procedure Clicked(Sender: TObject);
    procedure DblClicked(Sender: TObject);

    function HitCursor(x, y: integer): boolean;
    procedure calcRect(var rect:TRect);
    procedure WMContextMenu(var Message: TWMContextMenu); message WM_CONTEXTMENU;
    procedure WMHotkey(var Message: TWMHotKey); message WM_HOTKEY;

  protected
    procedure Paint; override;

    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      X: Integer; Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure VolumeChange;
    procedure HideHint(Sender: TObject);
    procedure updateHintString;
    procedure showHintWithTimeout;
    procedure OnTimer(Sender: TObject);

  public
    function VerticalBar: boolean;
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure HandleWheel(WheelDelta: integer);
    procedure UpdatePositionAndMute(pos: integer; mute: boolean);

    function HitCursorForAbsolutePosition(screenX, screenY: integer): boolean;

    property Vertical: boolean read FVertical write FVertical;
    property BandForm: TVolumeBandForm read FBandForm write FBandForm;
    property Position: Integer read FPos;
    property Mute: Boolean read FMute;
    property OnVolumeChange: TOnVolumeChange write FOnVolumeChange;
  end;

  TVolumeBandMenu = array [0..MENU_COUNT-1] of TNotifyEvent;
  TVolumeBandMenuChecked = array [0..MENU_COUNT-1] of boolean;

  TVolumeBandForm = class(TForm)
    procedure mnuSettingClick(Sender: TObject);
    procedure mnuMuteClick(Sender: TObject);
    procedure mnuOpenVolumeControlClick(Sender: TObject);
    procedure mnuOpenAudioPropertyClick(Sender: TObject);
    procedure mnuRefreshClick(Sender: TObject);

  private
    { Private declarations }
    VolumePanel: TVolumePanel;

    FVolume: TSoundVolume;
    FOnBandInfoUpdated: TOnBandInfoUpdated;
    FConfigDialog: TConfigDialog;
    FConfig: TDeskbarConfig;
    menuEventHandlers: TVolumeBandMenu;
    FMenuChecked: TVolumeBandMenuChecked;


{$IFDEF loggingDevice}
    log: Text;
{$ENDIF}

    procedure CMMouseWheel(var Message: TCMMouseWheel); message CM_MOUSEWHEEL;
    procedure WMApp(var Message: TMessage); message WM_APP;

    procedure onConfig;
    procedure onConfigDialogDestroyed(Sender: TObject);
  protected

    procedure OnVolumeChange(Sender: TObject);
    procedure init;
    procedure WndProc(var Message: TMessage); override;

  public
    { Public declarations }
    class function CreateWindow(dir: string; parent: HWND): TVolumeBandForm;
    destructor Destroy; override;


    function getPreferredWidth: integer;
    function getPreferredHeight: integer;

    procedure CloseConfig;
    procedure updateVolumePanel;

    procedure ChangeMute;
    procedure ShowConfigDialog;
    procedure ShowVolumeControl;
    procedure ShowAudioProperty;
    procedure SetIniDirectory(path: string);

    procedure setVertical(value: boolean);

    property Config: TDeskbarConfig read FConfig;
    property OnBandInfoUpdated: TOnBandInfoUpdated read FOnBandInfoUpdated write FOnBandInfoUpdated;
    property MenuHandler: TVolumeBandMenu read menuEventHandlers;
    property MenuChecked: TVolumeBandMenuChecked read FMenuChecked;
  end;

const
    BAND_HEIGHT = 14;
    MULTIMEDIA_PROPERTY_FILE_NAME = 'mmsys.cpl';
    EXE_VOLUME_CONTROL = 'sndvol32.exe';
    EXE_CONTROL_PANEL = 'control.exe';

implementation

{$R *.DFM}

uses Hook, Math;

const
//    V_MARGIN = 3;
//    H_MARGIN = 3;
    MAX_VOLUME = 100;
    SYSTEM_WHEEL_DELTA = 120;

    MENU_IDX_SETTING = 0;
    MENU_IDX_MUTE = 1;
    MENU_IDX_VOLUME = 2;
    MENU_IDX_AUDIO = 3;
    MENU_IDX_REFRESH = 4;





procedure TVolumePanel.WMContextMenu(var Message: TWMContextMenu);
begin
    // BandForm の親ウィンドウに直接転送
    // -- こうしないと，BandForm 側が，
    // 「マウス位置の子コントロールに再転送する」処理をしてくるせいか，
    // メッセージが２個に増殖してしまう
    PostMessage(BandForm.ParentWindow, WM_CONTEXTMENU, 0, Integer(Message.Pos));
    Message.Result := 0;
end;

procedure TVolumePanel.WMHotkey(var Message: TWMHotKey);
begin
    if (Message.HotKey = Hotkey.upId) then begin
        FPos := FPos + FBandForm.Config.HotkeyChange;
        if FPos > MAX_VOLUME then FPos := MAX_VOLUME;
        VolumeChange;
    end else if (Message.HotKey = Hotkey.downId) then begin
        FPos := FPos - FBandForm.Config.HotkeyChange;
        if FPos < 0 then FPos := 0;
        VolumeChange;
    end else if (Message.HotKey = Hotkey.muteId) then begin
        FBandForm.ChangeMute;
    end;
end;

procedure TVolumePanel.OnTimer(Sender: TObject);
begin
  FTimer.Enabled := false;
  FHintWindow.ReleaseHandle;
end;

procedure TVolumeBandForm.CMMouseWheel(var Message: TCMMouseWheel);
begin
    if Message.WheelDelta <> 0 then begin
        VolumePanel.HandleWheel(Message.WheelDelta);
    end;
end;

function TVolumePanel.HitCursorForAbsolutePosition(screenX, screenY: integer): boolean;
var
  topLeft, bottomRight: TPoint;
begin
    topLeft.X := 0;
    topLeft.Y := 0;
    topLeft := self.ClientToScreen(topLeft);

    bottomRight.X := Width;
    bottomRight.Y := Height;
    bottomRight := self.ClientToScreen(bottomRight);

    Result := (topLeft.X <= screenX) and (screenX <= bottomRight.X) and
              (topLeft.Y <= screenY) and (screenY <= bottomRight.Y);
end;

procedure TVolumePanel.HideHint(Sender: TObject);
begin
  FHintWindow.ReleaseHandle;
end;


procedure TVolumePanel.updateHintString;
begin
    // Hint 文字列を新しい値にここで書き換える -- 以前は画面更新時だったが，それだと画面更新まで，古い値が表示されてしまう
    Hint := IntToStr(FPos) + '%';
    if FMute then Hint := Hint + ' (Mute)';
end;

procedure TVolumePanel.HandleWheel(WheelDelta: integer);
begin
    FPos := FPos + Floor(FBandForm.Config.WheelChange * (WheelDelta * 1.0 / SYSTEM_WHEEL_DELTA));
    if FPos < 0 then FPos := 0;
    if FPos > MAX_VOLUME then FPos := MAX_VOLUME;
    VolumeChange;
end;

procedure TVolumePanel.showHintWithTimeout;
begin
    FTimer.Interval := 2500;
    FTimer.Enabled := true;
    FHintWindow.ActivateHint(getPosForHint, self.Hint);
end;

procedure TVolumePanel.Clicked(Sender: TObject);
begin
    FBandForm.SetFocus;
end;

procedure TVolumePanel.DblClicked(Sender: TObject);
begin
    if FBandForm.Config.DoubleClickMute and (FBandForm <> nil)  then begin
        FBandForm.ChangeMute;
    end;
end;

function TVolumePanel.getPosForHint: TRect;
var
    topleft: TPoint;
    hintWidth, hintHeight: integer;
    rect: TRect;
const
    X_MARGIN = 18;
    Y_MARGIN = 18;
begin
    topleft.X := self.Left;
    topleft.Y := self.Top;
    topleft := ClientToScreen(topleft);

    // とりあえず基本サイズを取得
    Rect := FHintWindow.CalcHintRect(100, Self.Hint, nil);
    hintWidth := Rect.Right - Rect.Left;
    hintHeight := Rect.Bottom - Rect.Top;

    // ツールバーの中央に表示するとした位置を計算
    Rect.Top := topleft.Y + (self.Height - hintHeight) div 2;
    Rect.Bottom := Rect.Top + hintHeight;

    if VerticalBar then begin
        // 縦方向のときは，自分が画面左半分にいるなら右に，
        // 右半分にいるなら左にポップアップ
        if (topleft.X < (Screen.Width div 2)) then begin
            Rect.Left := topleft.X + self.Width;
        end else begin
            // 左側に出すときだけ，ヒント領域サイズに依存して位置を決める
            Rect.Left := topleft.X - hintWidth;
        end;
    end else begin
        if (topleft.Y < (Screen.Height div 2)) then begin
            Rect.Left  := topleft.X + (self.Width - hintWidth) div 2;
            Rect.Top := Rect.Top + Y_MARGIN;
            Rect.Bottom := Rect.Bottom + Y_MARGIN;
        end else begin
            Rect.Left  := topleft.X + (self.Width - hintWidth) div 2;
            Rect.Top := Rect.Top - Y_MARGIN;
            Rect.Bottom := Rect.Bottom - Y_MARGIN;
        end;
    end;
    Rect.Right := Rect.Left + hintWidth;
    Result := rect;
end;

function TVolumePanel.HitCursor(x, y: integer): boolean;
var
  area: TRect;
begin
  calcRect(area);
  Result := (area.Left <= x) and (x <= area.Right)and
            (area.Top <= y) and (y <= area.Bottom);
end;

procedure DrawGradation(Canvas: TCanvas;
                        const Rect :TRect;       // 描画する矩形範囲
                        TotalLength: integer;    // 終了色の位置
                        stColor,edColor :TColor; //開始色、終了色
                        Vertical :Boolean);    //Trueのとき上から下のグラデーション
var
  i ,LineCount :integer;
  R            :TRect;
  BM           :TBitmap;
  stR,stG,stB,
  edR,edG,edB :Byte;
begin
  //先にRGB値をキャッシュ
  stR :=GetRValue(stColor); edR :=GetRValue(edColor);
  stG :=GetGValue(stColor); edG :=GetGValue(edColor);
  stB :=GetBValue(stColor); edB :=GetBValue(edColor);

   BM :=TBitmap.Create;
    try
      with BM,Rect do begin
        Width  :=Right-Left;
        Height :=Bottom-Top;
        R :=Bounds(0,0,Width,Height);
      end; //with
        BM.Canvas.CopyRect(R,Canvas,Rect);
   //縦の場合と横の場合で線を描く数を所得
      if Vertical then
        LineCount := BM.Height
      else
        LineCount := BM.Width;

    for i :=0 to LineCount-1 do begin
      //色をセット
      BM.Canvas.Pen.Color :=
      RGB(Round(stR+(edR-stR)/TotalLength*i),
          Round(stG+(edG-stG)/TotalLength*i),
          Round(stB+(edB-stB)/TotalLength*i));

      if Vertical then begin  //縦グラデーション
        BM.Canvas.MoveTo(0, LineCount-1-i);
        BM.Canvas.LineTo(BM.Width, LineCount-1-i);
      end
      else begin              //横グラデーション
        BM.Canvas.MoveTo(i,0);
        BM.Canvas.LineTo(i,BM.Height);
      end;
    end; //for
   //元のCanvasに戻す
   Canvas.CopyRect(Rect,BM.Canvas,R);
  finally
   BM.Free;
  end;
end;

procedure TVolumePanel.Paint;
var
    area: TRect;
    config: TDeskbarConfig;

    procedure PaintTransparentBackground;
    begin
        if FThemeAvailable then DrawThemeParentBackground(BandForm.Handle, Canvas.Handle, @area)
        else begin
            Canvas.Brush.Color := clBtnFace;
            Canvas.FillRect(area);
        end;
    end;

    procedure PaintRect;
    begin
        if config.EnableGradation then DrawGradation(Canvas, area, IfThen(VerticalBar, self.Height, self.Width), config.BarColor, config.GradationColor, VerticalBar)
        else Canvas.FillRect(area);
    end;

    procedure PaintHorizontal;
    begin
        area.Right := area.Left + Round((area.Right - area.Left) * FPos / (1.0 * MAX_VOLUME));
        PaintRect;

        if Mute then begin
            Canvas.Draw((self.Width - FMuteBitmap.Width) div 2, (self.Height - FMuteBitmap.Height) div 2, FMuteBitmap);
        end;
    end;

    procedure PaintVertical;
    begin
        area.Top := area.Bottom - Round((area.Bottom - area.Top) * FPos / (1.0 * MAX_VOLUME));
        PaintRect;

        if Mute then begin
            Canvas.Draw((self.Width - FMuteBitmapVertical.Width) div 2, (self.Height - FMuteBitmapVertical.Height) div 2, FMuteBitmapVertical);
        end;

    end;

begin
    config := FBandForm.Config;

    // draw a frame
    calcRect(area);
    if config.TransparentFrame then begin
        PaintTransparentBackground;
    end else if config.FrameHeight > 0 then begin
        Canvas.Brush.Color := config.FrameColor;
        Canvas.FillRect(area);
    end;
    area.Top := area.Top + config.FrameHeight;
    area.Bottom := area.Bottom - config.FrameHeight;
    area.Left := area.Left + config.FrameHeight;
    area.Right := area.Right - config.FrameHeight;

    // fill background
    if config.TransparentBackground then begin
        // if the background is not painted yet, paint the background.
        if not config.TransparentFrame then
            PaintTransparentBackground;
    end else begin
        Canvas.Brush.Color := config.BackColor;
        Canvas.FillRect(area);
    end;

    // draw volume bar
    Canvas.Brush.Color := config.BarColor;
    if VerticalBar then PaintVertical
    else PaintHorizontal;

end;

procedure TVolumePanel.calcRect(var rect:TRect);
begin
    rect.Top := 0;
    rect.Bottom := self.height;
    rect.Left := 0;
    rect.Right := self.Width;
{// VolumePanelのサイズが音量バー自体より大きい状態の実装
    if VerticalBar then begin
      rect.Left := (self.Width - BandForm.getPreferredHeight) div 2;
      rect.Right := rect.Left + BandForm.getPreferredHeight;
    end else begin
      rect.Top := (self.Height - BandForm.getPreferredHeight) div 2;
      rect.Bottom := rect.Top + BandForm.getPreferredHeight;
    end;
}
end;

constructor TVolumePanel.Create(AOwner: TComponent);
begin
    inherited Create(AOwner);
    FPos := 0;
    FVertical := false;
    FMuteBitmap := TBitmap.Create;
    FMuteBitmap.LoadFromResourceName(HInstance, 'BMP_MUTE');
    FMuteBitmapVertical := TBitmap.Create;
    FMuteBitmapVertical.LoadFromResourceName(HInstance, 'BMP_MUTE_VERTICAL');
    FHintWindow := THintWindow.Create(self);
    FHintWindow.Color := clInfoBk; // System 標準のツールチップ背景色
    FTimer := TTimer.Create(self);
    FTimer.Enabled := false;
    OnDblClick := DblClicked;
    OnClick := Clicked;
    OnMouseLeave := HideHint;
    OnExit := HideHint;
    OnResize := HideHint;
    FTimer.OnTimer := OnTimer;
    FThemeAvailable := isThemeAvailable;
end;

destructor TVolumePanel.Destroy;
begin
    FTimer.Free;
    FMuteBitmap.Free;
    FMuteBitmapVertical.Free;
    FHintWindow.Free;
    inherited Destroy;
end;


function TVolumePanel.VerticalBar: boolean;
begin
  Result := FVertical and (Bandform.Config.Orientation = SHOW_DESKBAR_ORIENTATION);
    //Result := Width < Height;
end;

procedure TVolumePanel.NewPosVertical(y: integer);
var
  margin: integer;
begin
    margin := BandForm.Config.FrameHeight; //IfThen(BandForm.Config.ShowWithoutFrame, 0, V_MARGIN);
    // 縦方向のときは，下が 0 ，上が　100
    if (self.Height > 0) then begin
        FPos := Round(MAX_VOLUME * (self.Height - margin - Y) * 1.0 / (self.Height - margin * 2));
        if FPos > MAX_VOLUME then FPos := MAX_VOLUME;
        if FPos < 0 then FPos := 0;
        VolumeChange; // --> MasterVolume に反映させにいく --> SetPosition で結果を受け取る --> 画面更新
    end;
end;

procedure TVolumePanel.NewPos(x: integer);
var
  margin: integer;
begin
    margin := BandForm.Config.FrameHeight; //IfThen(BandForm.Config.ShowWithoutFrame, 0, H_MARGIN);
    if (self.Width > 0) then begin
        FPos := Round(MAX_VOLUME * (X - margin) * 1.0 / (self.Width - margin * 2));
        if FPos > MAX_VOLUME then FPos := MAX_VOLUME;
        if FPos < 0 then FPos := 0;
        VolumeChange; // --> MasterVolume に反映させにいく --> SetPosition で結果を受け取る --> 画面更新
    end;
end;

procedure TVolumePanel.MouseDown(Button: TMouseButton; Shift: TShiftState;
      X: Integer; Y: Integer);
begin
    if (Button = mbLeft) and (Shift = [ssLeft]) and HitCursor(x, y) then begin
        // IgnoreLeftClick の場合だけ，ボタン押下位置を記録．
        // MouseDown 直後に飛んでくる同座標の MouseMove を無視するため．
        if BandForm.Config.IgnoreLeftClick then begin
          FButtonDown.Active := true;
          FButtonDown.X := X;
          FButtonDown.Y := Y;
        end;
        if not BandForm.Config.IgnoreLeftClick then begin
          if VerticalBar then
              NewPosVertical(y)
          else
              NewPos(x);
        end;
        FDragging := true;
    end;
    if Button = mbMiddle then begin
      FBandForm.ChangeMute;
    end;
end;


procedure TVolumePanel.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
    if FDragging then begin

        // ボタン押下後の座標移動なし MouseMove メッセージを無視する（ボタン押しっぱなしだとMouseMoveが飛んでくるっぽい？）
        if BandForm.Config.IgnoreLeftClick and FButtonDown.Active then begin
          if (FButtonDown.X = X) and (FButtonDown.Y = Y) then Exit;
          FButtonDown.Active := False;
        end;

        if VerticalBar then
            NewPosVertical(y)
        else
            NewPos(x);

        FHintWindow.ActivateHint(getPosForHint, self.Hint);
    end else begin
       if BandForm.Config.ShowPopupHint then FHintWindow.ActivateHint(getPosForHint, self.Hint);
    end;
end;

procedure TVolumePanel.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
    if Button = mbLeft then begin
        FDragging := false;
        if FBandForm.Config.BeepOnChange then SysUtils.Beep;
    end;

    if NOT BandForm.Config.ShowPopupHint then FHintWindow.ReleaseHandle;
end;

// 自身の Pos に応じて音量を設定しに行く
procedure TVolumePanel.VolumeChange;
begin
    updateHintString;
    if Assigned(FOnVolumeChange) then FOnVolumeChange(self);
end;

procedure TVolumePanel.UpdatePositionAndMute(pos: integer; mute: boolean);
begin
    FPos := pos;
    FMute := mute;
    updateHintString;
    if BandForm.Config.ShowPopupHint then showHintWithTimeout;
    Paint;
end;

function TVolumeBandForm.getPreferredWidth: integer;
begin
    Result := Config.MinWidth;
end;

function TVolumeBandForm.getPreferredHeight: integer;
begin
//  if VolumePanel.Vertical then
//    Result := BAND_HEIGHT * 2
//  else
    Result := Config.DeskbarHeight; //BAND_HEIGHT;
end;

procedure TVolumeBandForm.OnVolumeChange(Sender: TObject);
begin
    FVolume.setVolume(VolumePanel.Position);
end;

procedure TVolumeBandForm.SetIniDirectory(path: string);
begin
    FConfig := TDeskbarConfig.Create;
    FConfig.ReadIniFile(path);
end;


procedure TVolumeBandForm.init;
{$IFDEF loggingDevice}
var
    i: integer;
    s: string;
{$ENDIF}
begin
{$IFDEF loggingDevice}
    i := 0;
    s := 'C:\dev-log-';
    while (FileExists(s + IntToStr(i) + '.txt')) do i := i + 1;
    s := s + IntToStr(i) + '.txt';
    AssignFile(log, s);
    Rewrite(log);
{$ENDIF}
    menuEventHandlers[MENU_IDX_SETTING] := mnuSettingClick;
    menuEventHandlers[MENU_IDX_MUTE] := mnuMuteClick;
    menuEventHandlers[MENU_IDX_VOLUME] := mnuOpenVolumeControlClick;
    menuEventHandlers[MENU_IDX_AUDIO] := mnuOpenAudioPropertyClick;
    //menuEventHandlers[MENU_IDX_REFRESH] := mnuRefreshClick;

    FMenuChecked[MENU_IDX_SETTING] := false;
    FMenuChecked[MENU_IDX_MUTE] := false;
    FMenuChecked[MENU_IDX_VOLUME] := false;
    FMenuChecked[MENU_IDX_AUDIO] := false;
    //FMenuChecked[MENU_IDX_REFRESH] := false;

    self.Height := getPreferredHeight;

    VolumePanel := TVolumePanel.Create(self);

    VolumePanel.Parent := self;
    VolumePanel.BandForm := self;
    VolumePanel.Align := alClient;

    VolumePanel.DoubleBuffered := true;
    VolumePanel.ParentBackground := true;

    self.ParentBackground := true;

    VolumePanel.OnVolumeChange := self.OnVolumeChange;
    VolumePanel.ControlStyle := [csCaptureMouse, csClickEvents, csDoubleClicks];

    if isRunningOnVista then begin
        FVolume := TAudioEndPointWrapper.GetInstance(self)
    end else begin
        FVolume := TMixerWrapper.Create(self.Handle);
        TMixerWrapper(FVolume).OnUpdate := updateVolumePanel;
    end;
    FVolume.Config := FConfig;
    FVolume.selectTargetDevice;
    
    updateVolumePanel;


    FOnBandInfoUpdated := nil;
    FConfigDialog := nil;

    if FConfig.HookMouse then begin
      HookMouseWheel(VolumePanel);
    end;

    registerAtomForHotkey;
    if FConfig.EnableHotkey then begin
      setHotkey(FConfig.VolumeUpKey, FConfig.VolumeDownKey, FConfig.Mutekey, VolumePanel);
    end;


end;

procedure TVolumeBandForm.WndProc(var Message: TMessage);
begin
    case Message.Msg of
//        WM_DEVICECHANGE: begin
//{$IFDEF loggingDevice}
//          Write(log, 'DEVICE_CHANGE' + IntToStr(Message.WParam) + #13#10);
//          Flush(log);
//{$ENDIF}
//          if Message.WParam = DBT_DEVICEREMOVECOMPLETE then
//            mnuRefreshClick(nil);
//        end;
    MM_MIXM_CONTROL_CHANGE: begin
        if FVolume is TMixerWrapper then
            TMixerWrapper(FVolume).OnMixerControlChange(Message.wParam, Message.lParam);
{$IFDEF loggingDevice}
          Write(log, 'MIXER_CHANGED'#13#10);
          Flush(log);
{$ENDIF}
    end;
    WM_CONTEXTMENU: ; // Context Menu が２回表示されるのを防ぐ
    else
      inherited WndProc(Message);
    end;

end;

class function TVolumeBandForm.CreateWindow(dir: string; parent: HWND): TVolumeBandForm;
var
    form: TVolumeBandForm;
begin
    form := TVolumeBandForm.CreateParented(parent);
    form.SetIniDirectory(dir);
    form.init;
    Result := form;
end;

destructor TVolumeBandForm.Destroy;
begin
{$IFDEF loggingDevice}
    CloseFile(log);
{$ENDIF}
    UnhookMouseWheel(VolumePanel);
    resetHotkey(VolumePanel);
    unregisterAtomForHotkey;
    FVolume.Free;
    CloseConfig;
    FConfig.Free;
    inherited Destroy;
end;

procedure TVolumeBandForm.updateVolumePanel;
begin
{$IFDEF loggingDevice}
    if FMasterItem <> nil then begin
        Write(log, 'master volume: ' + IntToStr(FMasterItem.Volume) + #13#10);
        Write(log, 'master mute: ' + BoolToStr(FMasterItem.Mute) + #13#10);
    end else
        Write(log, 'master: NIL'#13#10);

    if FWaveItem <> nil then begin
        Write(log, 'master volume: ' + IntToStr(FWaveItem.Volume) + #13#10);
        Write(log, 'master mute: ' + BoolToStr(FWaveItem.Mute) + #13#10);
    end else
        Write(log, 'FMaster: NIL'#13#10);

    Flush(log);
{$ENDIF}
    if FVolume.active  then
        VolumePanel.UpdatePositionAndMute(FVolume.getVolume, FVolume.getMute)
    else
        VolumePanel.UpdatePositionAndMute(0, true);
    FMenuChecked[MENU_IDX_MUTE] := VolumePanel.Mute;
end;



procedure TVolumeBandForm.onConfig;
begin
    if Assigned(FOnBandInfoUpdated) then OnBandInfoUpdated;
    if FConfig.HookMouse then HookMouseWheel(VolumePanel)
    else UnhookMouseWheel(VolumePanel);

    if FConfig.EnableHotkey then setHotkey(FConfig.VolumeUpKey, FConfig.VolumeDownKey, FConfig.Mutekey, VolumePanel)
    else ResetHotkey(VolumePanel);

    FVolume.selectTargetDevice;
    updateVolumePanel;
    Repaint;
    //VolumePanel.paint;
end;

procedure TVolumeBandForm.mnuSettingClick(Sender: TObject);
begin
    ShowConfigDialog;
end;

procedure TVolumeBandForm.ShowConfigDialog;
var
    deviceList: TStringList;
begin
    if FConfigDialog = nil then begin
        FConfigDialog := TConfigDialog.Create(nil);
        FConfigDialog.OnConfig := self.onConfig;
        FConfigDialog.OnDestroy := self.onConfigDialogDestroyed;
    end;
    deviceList := TStringList.Create;
    FVolume.getDeviceList(deviceList);
    FConfigDialog.Execute(config, deviceList);
    deviceList.Free;
end;

procedure TVolumeBandForm.ChangeMute;
begin
    FVolume.ChangeMute;
end;

procedure TVolumeBandForm.mnuRefreshClick(Sender: TObject);
begin
    FVolume.Refresh;
    updateVolumePanel;
end;

procedure TVolumeBandForm.ShowVolumeControl;
var
    url: string;
    parameter: string;
    directory: string;
begin
    url := EXE_VOLUME_CONTROL;
    parameter := '';
    directory := GetCurrentDir;
    ShellExecute(self.Handle, nil, PChar(url), PChar(parameter), PChar(directory), SW_SHOWNORMAL);
end;

procedure TVolumeBandForm.ShowAudioProperty;
var
    url: string;
    parameter: string;
    directory: string;
begin
    url := EXE_CONTROL_PANEL;
    parameter := MULTIMEDIA_PROPERTY_FILE_NAME;
    directory := GetCurrentDir;
    ShellExecute(self.Handle, nil, PChar(url), PChar(parameter), PChar(directory), SW_SHOWNORMAL);
end;

procedure TVolumeBandForm.mnuMuteClick(Sender: TObject);
begin
    ChangeMute;
end;

procedure TVolumeBandForm.mnuOpenVolumeControlClick(Sender: TObject);
begin
    ShowVolumeControl;
end;

procedure TVolumeBandForm.mnuOpenAudioPropertyClick(Sender: TObject);
begin
    ShowAudioProperty;
end;

procedure TVolumeBandForm.setVertical(value: boolean);
begin
  VolumePanel.Vertical := value;
end;

procedure TVolumeBandForm.CloseConfig;
begin
    if FConfigDialog <> nil then begin
        FConfigDialog.Close;
        FConfigDialog := nil;
    end;
end;

procedure TVolumeBandForm.onConfigDialogDestroyed(Sender: TObject);
begin
    FConfigDialog := nil;
end;

procedure TVolumeBandForm.WMApp(var Message: TMessage);
begin
    updateVolumePanel;
end;



end.

