unit frmBand;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, ToolWin, ComCtrls;

type
  TBandForm = class(TForm)
    CoolBar1: TCoolBar;
    Label1: TLabel;
  private
    { Private 宣言 }
  public
    { Public 宣言 }
  end;

var
  BandForm: TBandForm;

implementation

{$R *.dfm}

(*


Title: ボリューム（音量）を変える

　ダブルクリックで出る音量コントロールの WAVE ボリュームだけなら、

    uses MMSystem;
      auxSetVolume(uDeviceID: UINT; dwVolume: DWORD);

または、

    MediaPlayer に MCIWNDM_SETVOLUME // WM_USER + 110 を送付

で変更できます。全体のボリューム調整はちょっと面倒です。
いや、MCIコマンドの達人なら簡単かも知れません。でも私は MCIコマ
ンドにうといんで...^^;）

// 全体のボリュームを変える例です
{
  SetVolume: ミキサーのミックス済みボリュームを設定します。
  MixerID: ミキサーのＩＤ（mixerGetNumDevs を参照）
  DstID: ミックス済ラインの番号（mixerGetDevCaps を参照）
  Value: ボリューム、0 ～ 65535
}
function SetVolume(MixerID, DstID: Integer; Value: WORD): Boolean;
var
  mmr: MMRESULT;
  DstLine: TMixerLine;
  MixerLineControls: TMixerLineControls;
  MixerCtrl: TMixerControl;
  MixerCtrlDetails: TMixerControlDetails;
  i: Integer;
  Volumes: Pointer;
begin
  ZeroMemory(@DstLine, sizeof(DstLine));
  with DstLine do
  begin
    cbStruct := 1024;
    dwDestination := DstID;
  end;
  mmr := mixerGetLineInfo(MixerID, @DstLine,
         MIXER_GETLINEINFOF_DESTINATION or MIXER_OBJECTF_MIXER);
  if mmr = MMSYSERR_NOERROR then
  begin
    ZeroMemory(@MixerLineControls, sizeof(MixerLineControls));
    with MixerLineControls do
    begin
      cbStruct := sizeof(TMixerLineControls);
      cbmxctrl := sizeof(TMixerControl);
      dwLineID := DstLine.dwLineID;
      dwControlType := MIXERCONTROL_CT_CLASS_FADER or
                       MIXERCONTROL_CONTROLTYPE_VOLUME;
      pamxctrl := @MixerCtrl;
      cControls := 1;
    end;
    ZeroMemory(@MixerCtrl, sizeof(MixerCtrl));
    with MixerCtrl do
      cbStruct := sizeof(TMIXERCONTROL);
    mmr := mixerGetLineControls(MixerID, @MixerLineControls,
      MIXER_GETLINECONTROLSF_ONEBYTYPE or MIXER_OBJECTF_MIXER);
    if mmr = MMSYSERR_NOERROR then
    begin
      ZeroMemory(@MixerCtrlDetails, sizeof(MixerCtrlDetails));
      with MixerCtrlDetails do
      begin
        cbStruct := sizeof(TMIXERCONTROLDETAILS);
        dwControlID := MixerCtrl.dwControlID;
        cChannels := DstLine.cChannels;
        cbDetails := sizeof(TMIXERCONTROLDETAILSUNSIGNED);

        GetMem(Volumes, cChannels * sizeof(DWORD));
        try
          paDetails := Volumes;
          for i := 0 to cChannels - 1 do
            PDWORD(Integer(Volumes) + sizeof(DWORD) * i)^ := value;

          mmr := mixerSetControlDetails(MixerID, @MixerCtrlDetails,
            MIXER_OBJECTF_MIXER or MIXER_SETCONTROLDETAILSF_VALUE);
        finally
          FreeMem(Volumes);
        end;
      end;
    end
    else; // ERROR of 'mixerGetLineControls'
  end
  else; // ERROR of 'mixerGetLineInfo'

  Result := mmr = MMSYSERR_NOERROR;
end;
*)
end.

