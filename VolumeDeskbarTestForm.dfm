object Form1: TForm1
  Left = 145
  Top = 263
  Width = 438
  Height = 178
  Caption = 'Form1'
  Color = clBtnFace
  Font.Charset = SHIFTJIS_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = #65325#65331' '#65328#12468#12471#12483#12463
  Font.Style = []
  OldCreateOrder = False
  PixelsPerInch = 96
  TextHeight = 12
  object Label1: TLabel
    Left = 48
    Top = 120
    Width = 33
    Height = 12
    Caption = 'Label1'
  end
  object Button1: TButton
    Left = 160
    Top = 16
    Width = 193
    Height = 33
    Caption = 'Show the Volume deskbar'
    TabOrder = 0
    OnClick = Button1Click
  end
  object Button2: TButton
    Left = 160
    Top = 64
    Width = 193
    Height = 33
    Caption = 'Close the Volume deskbar'
    TabOrder = 1
    OnClick = Button2Click
  end
end
