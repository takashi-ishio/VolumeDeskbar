// Band Object for Delphi
// This is based on Band Objects ver. 1.2 by Per Lindsoe Larsen.
// http://www.euromind.com/iedelphi

// Customized for Volume Deskbar by Takashi Ishio.

unit _DelphiBand;

interface

uses
  Windows, Classes, ActiveX, ShlObj, ComServ, ComObj, MMSystem,
  controls, SysUtils, messages, Forms,
  Shdocvw_tlb,
  DelphiBand_tlb,
  DelphiBandForm,
  Hook;


const

  DeskBand = '{00021492-0000-0000-C000-000000000046}';
  VerticalBand = '{00021493-0000-0000-C000-000000000046}';
  HorizontalBand = '{00021494-0000-0000-C000-000000000046}';



  Caption = 'Volume';  // Bands title
  BandType = DeskBand;
  ToolBand = FALSE;    // Create toolband

  CLSID_DelphiBand: TGUID = '{8E7BAB83-319C-4649-A14C-30FE7DD5A0F6}';
    // * Create your own unique identifier for each Band
    // In Delphi-IDE : Ctrl-Shift-G


type
  TDelphiBandFactory = class(TComObjectFactory)
  private
    procedure AddKeys;
    procedure RemoveKeys;
  public
    procedure UpdateRegistry(Register: Boolean); override;
  end;

  TDelphiBand = class(TComObject, IDeskBand, IPersist, IPersistStream, IObjectWithSite, IContextMenu, IInputObject)
  private
    MenuItems : Integer;
    HasFocus: Boolean;
    BandID: DWORD;
    SavedWndProc: twndmethod;
    ParentWnd: HWND;
    Site: IInputObjectSite;
    cmdTarget: IOleCommandTarget;
    BandForm: TVolumeBandForm;

    FFloating : boolean;
{$IFDEF logging}
    FInitialized: boolean;
    log: Text;
    function FileAssigned: Boolean;
{$ENDIF}
  public
    destructor Destroy; override;
    procedure Initialize; override;

   // IDeskBand methods
    function GetBandInfo(dwBandID, dwViewMode: DWORD; var pdbi: TDeskBandInfo):
      HResult; stdcall;
    function ShowDW(fShow: BOOL): HResult; stdcall;
    function CloseDW(dwReserved: DWORD): HResult; stdcall;
    function ResizeBorderDW(var prcBorder: TRect; punkToolbarSite: IUnknown;
      fReserved: BOOL): HResult; stdcall;
    function GetWindow(out wnd: HWnd): HResult; stdcall;
    function ContextSensitiveHelp(fEnterMode: BOOL): HResult; stdcall;
   // IPersistStream methods
    function GetClassID(out classID: TCLSID): HResult; stdcall;
    function IsDirty: HResult; stdcall;
    function Load(const stm: IStream): HResult; stdcall;
    function Save(const stm: IStream; fClearDirty: BOOL): HResult; stdcall;
    function GetSizeMax(out cbSize: Largeint): HResult; stdcall;
   // IObjectWithSite methods
    function SetSite(const pUnkSite: IUnknown): HResult; stdcall;
    function GetSite(const riid: TIID; out site: IUnknown): HResult; stdcall;
    // IContextMenu methods
    function QueryContextMenu(Menu: HMENU; indexMenu, idCmdFirst, idCmdLast, uFlags: UINT): HResult; stdcall;
    function InvokeCommand(var lpici: TCMInvokeCommandInfo): HResult; stdcall;
    function GetCommandString(idCmd, uType: UINT; pwReserved: PUINT; pszName: LPSTR; cchMax: UINT): HResult; stdcall;
    /// IInputObject methods
    function UIActivateIO(fActivate: BOOL; var lpMsg: TMsg): HResult; stdcall;
    function HasFocusIO: HResult; stdcall;
    function TranslateAcceleratorIO(var lpMsg: TMsg): HResult; stdcall;

    procedure FocusChange(bHasFocus: Boolean);
    procedure UpdateBandInfo;
    procedure BandWndProc(var Message: TMessage);
  end;



implementation

uses dialogs, Registry, Menus, TextResource, DeskbarConfig;


procedure TDelphiBand.Initialize;
{$IFDEF logging}
var
    s: String;
    i: integer;
{$ENDIF}
begin
{$IFDEF logging}
    if FileAssigned then begin
        Write(log, 'REUSED!');
        Flush(log);
        Close(log);
    end;
    FInitialized := true;
    i := 0;
    s := 'C:\deskbar-log-';
    while (FileExists(s + IntToStr(i) + '.txt')) do i := i + 1;
    s := s + IntToStr(i) + '.txt';
    AssignFile(log, s);
    Rewrite(log);
    Write(log, TimeToStr(Now));
    Flush(log);
{$ENDIF}
end;


{$IFDEF logging}
function TDelphiBand.FileAssigned: Boolean;
begin
    Result := FInitialized; //TTextRec(log).Handle > 0;
end;
{$ENDIF}

destructor TDelphiBand.Destroy;
begin
{$IFDEF logging}
    if FileAssigned then begin
        Write(log, 'Destroyed.'#13#10);
        Flush(log);
        Close(log);
    end;
{$ENDIF}
    inherited;
end;



procedure TDelphiBand.UpdateBandInfo;
(*
Band objects can send commands to their container.
Two commands are supported:
DBID_BANDINFOCHANGED
   The band's information has changed. The container will call the band
   object's GetBandInfo method to request the updated information.
DBID_MAXIMIZEBAND
The container will maximize the band.
*)
var
  vain, vaOut: OleVariant;
  PtrGuid: PGUID;
begin
{$IFDEF logging}
    if FileAssigned then begin
        Write(log, 'UpdateBandInfo'#13#10);
        Flush(log);
    end;
{$ENDIF}
    vaIn := Variant(BandID);
    New(PtrGUID);
    PtrGUID^ := IDESKBAND;
    cmdTarget.Exec(PtrGUID, DBID_BANDINFOCHANGED, OLECMDEXECOPT_DODEFAULT, vaIn, vaOut);
    Dispose(PtrGUID);
{$IFDEF logging}
    if FileAssigned then begin
        Write(log, 'End-UpdateBandInfo'#13#10);
        Flush(log);
    end;
{$ENDIF}
end;


function TDelphiBand.GetBandInfo(dwBandID, dwViewMode: DWORD; var pdbi: TDeskBandInfo): HResult;
// Retrieves the information for the band object.
begin
{$IFDEF logging}
    if FileAssigned then begin
        Write(log, 'GetBandInfo:' + IntToStr(dwViewMode) + ', ' + IntToStr(pdbi.dwMask) + #13#10);
        Flush(log);
    end;
{$ENDIF}

    BandId := dwBandID;
    FFloating := (dwViewMode and DBIF_VIEWMODE_FLOATING) <> 0;
    if BandForm <> nil then
      BandForm.setVertical((dwViewMode and DBIF_VIEWMODE_VERTICAL) <> 0);

    (*
    DBIM_MINSIZE:
    The minimum size of the band object.
    The minimum width is placed in the x member
    and the minimum height is placed in the y member.

    NB: In vertical bands is y=width e.g.:
        pdbi.ptMinSize.y:=Bandform.Width;
    *)
    if (pdbi.dwMask and DBIM_MINSIZE) <> 0 then begin
      // ècï˚å¸ï\é¶ÇÃÇ∆Ç´Ç…ècÇ…èkÇﬂÇΩÇ¢êlÇ…ÇÕÅC
      // PreferredWIdth = 16 Ç≈ëŒâûÇµÇƒÇ‡ÇÁÇ§
      // Åiècï˚å¸ÇÃÇ∆Ç´ÅCècïùÇÃç≈ëÂílÇåàÇﬂÇÈÇ±Ç∆ÇÕÇ≈Ç´Ç»Ç¢ -- É^ÉXÉNÉoÅ[îzíuàÀë∂Åj

        pdbi.ptMinSize.x := Bandform.getPreferredWidth;
        pdbi.ptMinSize.y := Bandform.getPreferredHeight;

      //ècï˚å¸ï\é¶Ç≈Ç©Ç¬êÖïΩï˚å¸ÇÃÇ∆Ç´ÇÕÅCècâ°ÇÃç≈è¨ïùÇì¸ÇÍë÷Ç¶ÇÈ
      if (BandForm.Config.Orientation = SHOW_ALWAYS_HORIZONTAL) and ((FFloating) or ((dwViewMode and DBIF_VIEWMODE_VERTICAL) <> 0)) then begin
        pdbi.ptMinSize.y := Bandform.getPreferredWidth;
        pdbi.ptMinSize.x := Bandform.getPreferredHeight - 8; // -8 ÇÕí≤êÆóp--Ç»Ç∫Ç©ècï˚å¸ÇÃÇŸÇ§Ç™ÅCç≈è¨ê›íËÇÃècïùÇÊÇËçLÇ™Ç¡ÇƒÇµÇ‹Ç§ÅiWindows ìIå¿äE?Åj
      end;
    end;

    (*
    DBIM_MAXSIZE:
    The maximum size of the band object.
    The maximum height is placed in the y member
    and the x member is ignored. If there is no
    limit for the maximum height, -1 should be used.
    *)
    if (pdbi.dwMask and DBIM_MAXSIZE) <> 0 then begin
        pdbi.ptMaxSize.x := 0; //IGNORED
        pdbi.ptMaxSize.y := -1;
    end;


    (*
    DBIM_INTEGRAL:
    the sizing step value of the band object.
    The vertical step value is placed in the y member,
    and the x member is ignored. The step value determines
    in what increments the band will be resized.
    This member is ignored if dwModeFlags does not
    contain DBIMF_VARIABLEHEIGHT.
    *)
    if (pdbi.dwMask and DBIM_INTEGRAL) <> 0 then begin
        pdbi.ptIntegral.x := 0; // IGNORED
        pdbi.ptIntegral.y := 12;
    end;

    (*
    DBIM_ACTUAL:
    The ideal size of the band object. The ideal width
    is placed in the x member and the ideal height is placed
    in the y member. The band container will attempt to use
    these values, but the band is not guaranteed to be this size.
    *)
    if (pdbi.dwMask and DBIM_ACTUAL) <> 0 then begin
        pdbi.ptActual.x := Bandform.Width;
        pdbi.ptActual.y := Bandform.getPreferredHeight;
    end;

    (*
    DBIM_MODEFLAGS:
    A value that receives a set of flags that define the mode of
    operation for the band object. This must be one or a combination
    of the following values:

    DBIMF_NORMAL:  The band is normal in all respects. The other mode flags modify this flag.
    DBIMF_VARIABLEHEIGHT:  The height of the band object can be changed.
            The ptIntegral member defines the step value by which the band object can be resized.
    DBIMF_DEBOSSED:  The band object is displayed with a sunken appearance.
    DBIMF_BKCOLOR:  The band will be displayed with the background color specified in crBkgnd
    *)
    if (pdbi.dwMask and DBIM_MODEFLAGS) <> 0 then begin
        pdbi.dwModeFlags := DBIMF_NORMAL;
//        pdbi.dwModeFlags := DBIMF_VARIABLEHEIGHT;
    end;

    (*
    DBIM_BKCOLOR:
    A value that eceives the background color of the band.
    This member is ignored if dwModeFlags does not contain the DBIMF_BKCOLOR flag.
    *)
    if (pdbi.dwMask and DBIM_BKCOLOR) <> 0 then begin
        pdbi.dwMask := pdbi.dwMask and (not DBIM_BKCOLOR);
    end;


    (*
    DBIM_TITLE:
    the title of the band.
    *)
    if (Pdbi.dwMask and DBIM_TITLE) = DBIM_TITLE then begin
        FillChar(pdbi.wszTitle, SizeOf(Caption) + 1, ' ');
        StringToWideChar(Caption, @pdbi.wszTitle, Length(Caption) + 1);
    end;

    Result := S_OK;

{$IFDEF logging}
    if FileAssigned then begin
        Write(log, 'End-GetBandInfo'#13#10);
        Flush(log);
    end;
{$ENDIF}
end;


function TDelphiBand.QueryContextMenu(Menu: HMENU; indexMenu, idCmdFirst, idCmdLast, uFlags: UINT): HResult;
var
    i: Cardinal;
    caption: string;
    flag: Cardinal;
begin
    for i:=MENU_COUNT-1 downto 0 do begin
        caption := MENU_STRINGS[i][BandForm.Config.Language];

        If BandForm.MenuChecked[i] then flag := MF_STRING or MF_BYPOSITION or MF_CHECKED
        else flag := MF_STRING or MF_BYPOSITION;

        InsertMenu(Menu, indexMenu, flag, idCmdFirst + i, PChar(caption));
    end;
    MenuItems := MENU_COUNT; //BandForm.PopupMenu1.Items.Count;
    Result := MenuItems;
end;


function TDelphiBand.InvokeCommand(var lpici: TCMInvokeCommandInfo): HResult;
begin
    if (HiWord(Integer(lpici.lpVerb)) <> 0) or
       (LoWord(lpici.lpVerb) > MenuItems-1) then begin
        Result := E_FAIL;
        Exit;
    end;
    BandForm.MenuHandler[LoWord(lpici.lpVerb)](self);
    Result := NO_ERROR;
end;


procedure TDelphiBand.BandWndProc(var Message: TMessage);
begin
// Notify the browser when the band has focus so Accelerator
// keys are translated.
{$IFDEF logging}
     if FileAssigned then begin
        Write(log, Format('%p', [Pointer(self)]));
        Write(log, 'WP:' + IntToStr(Message.Msg) +#13#10);
        Flush(log);
     end;
{$ENDIF}
    if (Message.Msg = WM_PARENTNOTIFY)  then
    begin
        Hasfocus:=True;
        FocusChange(True);
    end;
    SavedWndProc(Message);
{$IFDEF logging}
    if FileAssigned then begin
        Write(log, 'E-WP:' + IntToStr(Message.Msg) +#13#10);
        Flush(log);
    end;
{$ENDIF}
end;

function TDelphiBand.GetWindow(out wnd: HWnd): HResult;
begin
{$IFDEF logging}
    if FileAssigned then begin
        Write(log, 'GetWindow'#13#10);
        Flush(log);
    end;
{$ENDIF}
    if not Assigned(BandForm) then
    begin
{$IFDEF logging}
        if FileAssigned then begin
            Write(log, 'FormCreate'#13#10);
            Flush(log);
        end;
{$ENDIF}
        BandForm := TVolumeBandForm.CreateWindow(ExtractFilePath(ComServer.ServerFileName), ParentWnd);
        BandForm.OnBandInfoUpdated := self.UpdateBandInfo;
        SavedWndProc := Bandform.WindowProc;
        Bandform.WindowProc := BandWndProc;
    end;

    Wnd := Bandform.Handle;
    Result := S_OK;
end;

procedure TDelphiBand.FocusChange(bHasFocus: Boolean);
begin
// Informs the browser that the focus has changed.
    if (Site <> nil) then Site.OnFocusChangeIS(Self, bHasFocus);
end;

function TDelphiBand.TranslateAcceleratorIO(var lpMsg: TMsg): HResult;
// Passes keyboard accelerators to the object.
begin
    if (lpMsg.WParam <> VK_TAB) then begin
        TranslateMessage(lpMSg);
        DispatchMessage(lpMsg);
        Result := S_OK;
    end else Result := S_FALSE;
end;


function TDelphiBand.HasFocusIO: HResult;
// Determines if one of the object's windows has the keyboard focus.
begin
    Result:= Integer(not HasFocus);
end;


function TDelphiBand.UIActivateIO(fActivate: BOOL; var lpMsg: TMsg): HResult;
// Activates or deactivates the object.
begin
    Hasfocus:=fActivate;
    if HasFocus then Bandform.SetFocus;
    Result := S_OK;
end;


function TDelphiBand.GetCommandString(idCmd, uType: UINT; pwReserved: PUINT; pszName: LPSTR; cchMax: UINT): HResult;
begin
    Result := NOERROR;
end;


function TDelphiBand.SetSite(const pUnkSite: IUnknown): HResult;
// When the user selects an Explorer Bar, the container calls
// the corresponding band object's SetSite method. The punkSite
// parameter will be set to the site's IUnknown pointer.
begin
    if pUnkSite <> nil then begin

        Site := pUnkSite as IInputObjectSite;

        (pUnkSite as IOleWindow).GetWindow(ParentWnd);

        cmdTarget := pUnkSite as IOleCommandTarget;

{$IFDEF logging}
        if FileAssigned then begin
            Write(log, 'SetSite-New:' + IntToStr(ParentWnd) + #13#10);
            Flush(log);
        end;
{$ENDIF}
    end else begin
        // When pUnkSite is nil, the band is being removed.
        Site := nil;
        cmdTarget := nil;
        ParentWnd := HWnd(nil);
{$IFDEF logging}
        if FileAssigned then begin
            Write(log, 'SetSite-NULL'#13#10);
            Flush(log);
        end;
{$ENDIF}
    end;
    Result := S_OK;
end;

function TDelphiBand.GetSite(const riid: TIID; out site: IUnknown): HResult;
// Retrieves the last site set with SetSite.
begin
  if Assigned(Site) then Result := Site.QueryInterface(riid, site)
  else Result := E_FAIL;
end;

function TDelphiBand.GetClassID(out classID: TCLSID): HResult;
begin
  classID := CLSID_DelphiBand;
  Result := S_OK;
end;


function TDelphiBand.CloseDW(dwReserved: DWORD): HResult;
begin
{$IFDEF logging}
  if FileAssigned then begin
      Write(log, 'CloseDW');
      Flush(log);
  end;
{$ENDIF}
  if BandForm <> nil then begin
    BandForm.CloseConfig;
    BandForm.Free;
    BandForm := nil;
    //BandForm.Release;
  end;
  Result := S_OK;
end;


function TDelphiBand.ContextSensitiveHelp(fEnterMode: BOOL): HResult;
begin
    Result := E_NOTIMPL;
end;

function TDelphiBand.ShowDW(fShow: BOOL): HResult;
begin
{$IFDEF logging}
    if FileAssigned then begin
        Write(log, 'ShowDW'#13#10);
        Flush(log);
    end;
{$ENDIF}
    Hasfocus:=fShow;
    FocusChange(fShow);
    Result := S_OK;
{$IFDEF logging}
    if FileAssigned then begin
        Write(log, 'End-ShowDW'#13#10);
        Flush(log);
    end;
{$ENDIF}
end;


function TDelphiBand.ResizeBorderDW(var prcBorder: TRect; punkToolbarSite: IUnknown;
  fReserved: BOOL): HResult;
begin
    Result := E_NOTIMPL;
end;

function TDelphiBand.IsDirty: HResult;
begin
    Result := S_FALSE;
end;

function TDelphiBand.Load(const stm: IStream): HResult;
begin
    Result := S_OK;
end;

function TDelphiBand.Save(const stm: IStream; fClearDirty: BOOL): HResult;
begin
    Result := S_OK;
end;

function TDelphiBand.GetSizeMax(out cbSize: Largeint): HResult;
begin
    Result := E_NOTIMPL;
end;


procedure TDelphiBandFactory.UpdateRegistry(Register: Boolean);
begin
    inherited UpdateRegistry(Register);
    if Register then AddKeys else RemoveKeys;
end;

procedure TDelphiBandFactory.AddKeys;
var
    S: string;
begin
    S := GUIDToString(CLSID_DelphiBand);
    with TRegistry.Create do begin
        try
            if BandType <> DeskBand then begin
                DeleteKey('Software\Microsoft\Windows\CurrentVersion\Explorer\Discardable\PostSetup\Component Categories\' + VerticalBand + '\Enum');
                DeleteKey('Software\Microsoft\Windows\CurrentVersion\Explorer\Discardable\PostSetup\Component Categories\' + HorizontalBand + '\Enum');
            end;

            RootKey := HKEY_CLASSES_ROOT;
            if OpenKey('CLSID\' + S, True) then begin
                WriteString('', '&Volume Deskbar');
                CloseKey;
            end;
            if OpenKey('CLSID\' + S + '\InProcServer32', True) then begin
                WriteString('ThreadingModel', 'Apartment');
                CloseKey;
            end;
            if OpenKey('CLSID\' + S + '\Implemented Categories\' + BandType, True) then
                CloseKey;

            if Toolband then begin
                RootKey := HKEY_LOCAL_MACHINE;
                if OpenKey('SOFTWARE\Microsoft\Internet Explorer\Toolbar', True) then begin
                    WriteString(S, '');
                    CloseKey;
                end;
            end;
        finally
            Free;
        end;
    end;
end;

procedure TDelphiBandFactory.RemoveKeys;
var
    S: string;
begin
    S := GUIDToString(CLSID_DelphiBand);
    with TRegistry.Create do begin
        try
            RootKey := HKEY_CLASSES_ROOT;

            if BandType = DeskBand then
            DeleteKey('Component Categories\' + DeskBand + '\Enum');

            DeleteKey('CLSID\' + S + '\Implemented Categories\' + BandType);
            DeleteKey('CLSID\' + S + '\InProcServer32');
            DeleteKey('CLSID\' + S);
            Closekey;

            if ToolBand then begin
                RootKey := HKEY_LOCAL_MACHINE;
                OpenKey('Software\Microsoft\Internet Explorer\Toolbar', FALSE);
                DeleteValue(s);
                CloseKey;
            end;
        finally
            Free;
        end;
    end;
end;


initialization
    TDelphiBandFactory.Create(ComServer, TDelphiBand, CLSID_DelphiBand, '', Caption, ciMultiInstance);

end.

