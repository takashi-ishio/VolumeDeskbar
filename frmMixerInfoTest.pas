unit frmMixerInfoTest;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, Mixers, RegWatch;

type
  TMixerInfoTestForm = class(TForm)
    Memo1: TMemo;
    Button1: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure Button1Click(Sender: TObject);
  private
    { Private êÈåæ }
    mixer: TMixer;
    watch: TRegWatcher;
    procedure ControlChanged(Sender: TMixer; Dev: TMixerDev; Item: TMixerItem; Ctrl: TMixerCtrl);
    procedure LineChanged(Sender: TMixer; Dev: TMixerDev; Item: TMixerItem);
    procedure NotifyProc;
  public
    { Public êÈåæ }
  end;

var
  MixerInfoTestForm: TMixerInfoTestForm;

implementation

{$R *.dfm}

procedure TMixerInfoTestForm.FormCreate(Sender: TObject);
begin
    mixer := TMixer.Create(nil);
    mixer.Scan;
    mixer.OnControlChange := self.ControlChanged;
    mixer.OnLineChange := self.LineChanged;
    watch := TRegWatcher.Create(self.NotifyProc);
end;

procedure TMixerInfoTestForm.ControlChanged(Sender: TMixer; Dev: TMixerDev; Item: TMixerItem; Ctrl: TMixerCtrl);
begin
    memo1.Lines.Add('Control Changed');
    //Button1Click(Sender);
end;

procedure TMixerInfoTestForm.LineChanged(Sender: TMixer; Dev: TMixerDev; Item: TMixerItem);
begin
    memo1.Lines.Add('Line Changed');
    //Button1Click(Sender);
end;

procedure TMixerInfoTestForm.NotifyProc;
var
    i: integer;
begin
    MixerInfoTestForm.Memo1.Lines.Add(TimeToStr(now) +  'UPDATED!');
    //mixer.Free;
    //mixer := TMixer.Create(nil);
    mixer.Scan;
    for i:=0 to mixer.Count-1 do begin
        Memo1.Lines.Add(IntToStr(i) + ': ' + mixer.Devs[i].Name);
    end;
    Memo1.Lines.add('NEW_VOLUME=' + IntToStr(mixer.MasterVolume));

end;

procedure TMixerInfoTestForm.FormDestroy(Sender: TObject);
begin
    mixer.Free;
    watch.Free;
end;

procedure TMixerInfoTestForm.Button1Click(Sender: TObject);
var
    i: integer;
begin
    mixer.Free;
    mixer := TMixer.Create(nil);
    mixer.Scan;
    for i:=0 to mixer.Count-1 do begin
        Memo1.Lines.Add(IntToStr(i) + ': ' + mixer.Devs[i].Name);
    end;
    Memo1.Lines.add('CURRENT_VOLUME=' + IntToStr(mixer.MasterVolume));
end;

end.
