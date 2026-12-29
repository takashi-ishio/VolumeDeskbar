unit VolumeDeskbarTestForm;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls,
  DelphiBandForm;

type
  TForm1 = class(TForm)
    Button1: TButton;
    Button2: TButton;
    Label1: TLabel;
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
  private
    { Private êÈåæ }
    bandForm: TVolumeBandForm;
  public
    { Public êÈåæ }
    procedure BandInfoUpdate;
  end;

var
  Form1: TForm1;

implementation

{$R *.dfm}

procedure TForm1.BandInfoUpdate;
begin
    Label1.Caption := 'BandInfo Upadted: ' + DateToStr(Now);
end;

procedure TForm1.Button1Click(Sender: TObject);
begin
    if not assigned(BandForm) then begin
        bandForm := TVolumeBandForm.CreateWindow(ExtractFilePath(Application.ExeName), 0);
        bandForm.OnBandInfoUpdated := self.BandInfoUpdate;
        bandForm.Width := 150;
        bandForm.Left := 300;
        bandForm.Top := 200;
        bandForm.AlphaBlend := false;
    end;
    bandForm.Show;
end;

procedure TForm1.Button2Click(Sender: TObject);
begin
    if Assigned(bandForm) then begin
        bandForm.Close;
        bandForm.Free;
        bandForm := nil;
    end;
end;

end.
