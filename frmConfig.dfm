object ConfigDialog: TConfigDialog
  Left = 143
  Top = 143
  BorderIcons = [biSystemMenu]
  BorderStyle = bsDialog
  Caption = 'Volume Deskbar'
  ClientHeight = 432
  ClientWidth = 445
  Color = clBtnFace
  Font.Charset = SHIFTJIS_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = #65325#65331' '#65328#12468#12471#12483#12463
  Font.Style = []
  KeyPreview = True
  OldCreateOrder = False
  OnClose = FormClose
  OnKeyDown = FormKeyDown
  PixelsPerInch = 96
  TextHeight = 12
  object CopyrightLabel: TLabel
    Left = 32
    Top = 394
    Width = 165
    Height = 24
    Caption = 'Copyright (C) Takashi Ishio, 2005-2007, All Rights Reserved.'
    WordWrap = True
  end
  object VersionLabel: TLabel
    Left = 32
    Top = 380
    Width = 116
    Height = 12
    Caption = 'Volume Deskbar 1.0.13'
  end
  object cmdOK: TButton
    Left = 248
    Top = 385
    Width = 65
    Height = 33
    Caption = 'OK'
    Default = True
    TabOrder = 1
    OnClick = cmdOKClick
  end
  object cmdCancel: TButton
    Left = 328
    Top = 385
    Width = 65
    Height = 33
    Cancel = True
    Caption = 'Cancel'
    TabOrder = 2
    OnClick = cmdCancelClick
  end
  object PageControl1: TPageControl
    Left = 8
    Top = 8
    Width = 417
    Height = 361
    ActivePage = TabSheet4
    TabOrder = 0
    object TabSheet4: TTabSheet
      Caption = 'Color'
      ImageIndex = 3
      object ColorGroupBox: TGroupBox
        Left = 20
        Top = 16
        Width = 361
        Height = 225
        Caption = 'Color'
        TabOrder = 0
        object VolumeColorLabel: TLabel
          Left = 16
          Top = 29
          Width = 118
          Height = 12
          Caption = 'Color of Sound Volume'
        end
        object FrameColorLabel: TLabel
          Left = 16
          Top = 153
          Width = 77
          Height = 12
          Caption = 'Color of Frame'
        end
        object BackColorLabel: TLabel
          Left = 16
          Top = 95
          Width = 105
          Height = 12
          Caption = 'Color of Background'
        end
        object BarColorBox: TColorBox
          Left = 208
          Top = 26
          Width = 137
          Height = 22
          Style = [cbStandardColors, cbExtendedColors, cbSystemColors, cbCustomColor, cbPrettyNames]
          ItemHeight = 16
          TabOrder = 0
        end
        object GradationColorBox: TColorBox
          Left = 208
          Top = 58
          Width = 137
          Height = 22
          Style = [cbStandardColors, cbExtendedColors, cbSystemColors, cbCustomColor, cbPrettyNames]
          ItemHeight = 16
          TabOrder = 2
        end
        object BackColorBox: TColorBox
          Left = 208
          Top = 92
          Width = 137
          Height = 22
          Style = [cbStandardColors, cbExtendedColors, cbSystemColors, cbCustomColor, cbPrettyNames]
          ItemHeight = 16
          TabOrder = 3
        end
        object FrameColorBox: TColorBox
          Left = 208
          Top = 150
          Width = 137
          Height = 22
          Style = [cbStandardColors, cbExtendedColors, cbSystemColors, cbCustomColor, cbPrettyNames]
          ItemHeight = 16
          TabOrder = 5
        end
        object EnableGradationBox: TCheckBox
          Left = 28
          Top = 60
          Width = 174
          Height = 17
          Caption = 'Gradation (Right Side Color)'
          TabOrder = 1
        end
        object TransparentBackground: TCheckBox
          Left = 28
          Top = 122
          Width = 197
          Height = 17
          Caption = 'Enable Transparent Background'
          TabOrder = 4
        end
        object TransparentFrame: TCheckBox
          Left = 28
          Top = 178
          Width = 197
          Height = 17
          Caption = 'Enable Transparent Frame'
          TabOrder = 6
        end
      end
    end
    object TabSheet5: TTabSheet
      Caption = 'Appearance'
      ImageIndex = 4
      object AppearanceGroupBox: TGroupBox
        Left = 20
        Top = 164
        Width = 361
        Height = 113
        Caption = 'Appearance Options'
        TabOrder = 0
        object OrientationLabel: TLabel
          Left = 28
          Top = 32
          Width = 116
          Height = 12
          Caption = 'Orientation of Deskbar'
        end
        object OrientationBox: TComboBox
          Left = 204
          Top = 29
          Width = 137
          Height = 20
          Style = csDropDownList
          ItemHeight = 12
          ItemIndex = 0
          TabOrder = 0
          Text = 'Same as Taskbar'
          Items.Strings = (
            'Same as Taskbar'
            'Always Horizontal')
        end
        object ShowPopupHintBox: TCheckBox
          Left = 36
          Top = 69
          Width = 265
          Height = 17
          Caption = 'Show current volume in popup hint.'
          TabOrder = 1
        end
      end
      object SizeGroupBox: TGroupBox
        Left = 20
        Top = 23
        Width = 361
        Height = 121
        Caption = 'Length and Thickness'
        TabOrder = 1
        object DeskbarHeightLabel: TLabel
          Left = 16
          Top = 29
          Width = 157
          Height = 12
          Caption = 'Height (Thickness) of Deskbar'
        end
        object MinimumWidthLabel: TLabel
          Left = 16
          Top = 92
          Width = 183
          Height = 12
          Caption = 'Minimum Width (Length) of Deskbar'
        end
        object FrameHeightLabel: TLabel
          Left = 16
          Top = 61
          Width = 147
          Height = 12
          Caption = 'Height (Thickness) of Frame'
        end
        object DeskbarHeightEdit: TEdit
          Left = 232
          Top = 26
          Width = 41
          Height = 20
          ImeMode = imDisable
          TabOrder = 0
          Text = '16'
        end
        object DeskbarHeight: TUpDown
          Left = 273
          Top = 26
          Width = 16
          Height = 20
          Associate = DeskbarHeightEdit
          Min = 8
          Max = 20
          Position = 16
          TabOrder = 1
        end
        object FrameHeightEdit: TEdit
          Left = 232
          Top = 58
          Width = 41
          Height = 20
          ImeMode = imDisable
          TabOrder = 2
          Text = '3'
        end
        object FrameHeight: TUpDown
          Left = 273
          Top = 58
          Width = 16
          Height = 20
          Associate = FrameHeightEdit
          Max = 8
          Position = 3
          TabOrder = 3
        end
        object MinWidthEdit: TEdit
          Left = 232
          Top = 89
          Width = 41
          Height = 20
          ImeMode = imDisable
          TabOrder = 4
          Text = '60'
        end
        object MinWidth: TUpDown
          Left = 273
          Top = 89
          Width = 16
          Height = 20
          Associate = MinWidthEdit
          Min = 16
          Max = 500
          Position = 60
          TabOrder = 5
        end
      end
    end
    object TabSheet2: TTabSheet
      Caption = 'Volume Control'
      ImageIndex = 1
      object TargetGroupBox: TGroupBox
        Left = 20
        Top = 214
        Width = 361
        Height = 97
        Caption = 'Target'
        TabOrder = 1
        object ControlTargetLabel: TLabel
          Left = 37
          Top = 32
          Width = 74
          Height = 12
          Caption = 'Control Target'
        end
        object TargetDeviceLabel: TLabel
          Left = 37
          Top = 65
          Width = 72
          Height = 12
          Caption = 'Target Device'
        end
        object ControlTargetList: TComboBox
          Left = 133
          Top = 26
          Width = 137
          Height = 20
          Style = csDropDownList
          ItemHeight = 12
          ItemIndex = 0
          TabOrder = 0
          Text = 'Master Volume'
          Items.Strings = (
            'Master Volume'
            'Wave'
            'Master and Wave')
        end
        object TargetDeviceList: TComboBox
          Left = 133
          Top = 61
          Width = 137
          Height = 20
          Style = csDropDownList
          ItemHeight = 12
          TabOrder = 1
        end
      end
      object MouseOperationGroupBox: TGroupBox
        Left = 20
        Top = 16
        Width = 361
        Height = 185
        Caption = 'Mosue Operation'
        TabOrder = 0
        object WheelLabel: TLabel
          Left = 40
          Top = 27
          Width = 170
          Height = 12
          Caption = 'Volume changed by mouse wheel'
        end
        object DoubleClickMuteCheck: TCheckBox
          Left = 44
          Top = 87
          Width = 233
          Height = 17
          Caption = 'Double-clicking switches Mute status.'
          TabOrder = 3
        end
        object WheelUpDown: TUpDown
          Left = 265
          Top = 24
          Width = 16
          Height = 20
          Associate = WheelEdit
          Max = 25
          Position = 25
          TabOrder = 1
        end
        object WheelEdit: TEdit
          Left = 232
          Top = 24
          Width = 33
          Height = 20
          TabOrder = 0
          Text = '25'
        end
        object BeepOnChangeCheck: TCheckBox
          Left = 44
          Top = 119
          Width = 209
          Height = 17
          Caption = 'Beep after the volume is changed.'
          TabOrder = 4
        end
        object IgnoreSingleClickCheck: TCheckBox
          Left = 44
          Top = 56
          Width = 257
          Height = 17
          Caption = 'Single-clicking does not change the volume.'
          TabOrder = 2
        end
        object HookMouseCheck: TCheckBox
          Left = 44
          Top = 152
          Width = 301
          Height = 17
          Caption = 'Enable wheel without click. (Hook all mouse operation.)'
          TabOrder = 5
        end
      end
    end
    object TabSheet3: TTabSheet
      Caption = 'Hotkey'
      ImageIndex = 2
      object HotkeyGroupbox: TGroupBox
        Left = 20
        Top = 16
        Width = 361
        Height = 225
        Caption = 'Hotkey'
        TabOrder = 0
        object HotkeyChangeLabel: TLabel
          Left = 56
          Top = 80
          Width = 138
          Height = 12
          Caption = 'Volume changed by hotkey'
        end
        object HotkeyUpLabel: TLabel
          Left = 56
          Top = 112
          Width = 76
          Height = 12
          Caption = 'Volume up key'
        end
        object HotkeyDownLabel: TLabel
          Left = 56
          Top = 144
          Width = 90
          Height = 12
          Caption = 'Volume down key'
        end
        object HotkeyMuteLabel: TLabel
          Left = 56
          Top = 176
          Width = 48
          Height = 12
          Caption = 'Mute Key'
        end
        object HotkeysCheck: TCheckBox
          Left = 32
          Top = 40
          Width = 186
          Height = 17
          Caption = 'Enable Hotkeys'
          TabOrder = 0
        end
        object VolumeUpKey: THotKey
          Left = 168
          Top = 112
          Width = 145
          Height = 17
          HotKey = 49217
          Modifiers = [hkCtrl, hkAlt]
          TabOrder = 3
        end
        object Edit1: TEdit
          Left = 216
          Top = 77
          Width = 33
          Height = 20
          TabOrder = 1
          Text = '25'
        end
        object HotkeyVolumeUpdown: TUpDown
          Left = 249
          Top = 77
          Width = 16
          Height = 20
          Associate = Edit1
          Max = 25
          Position = 25
          TabOrder = 2
        end
        object VolumeDownKey: THotKey
          Left = 168
          Top = 144
          Width = 145
          Height = 17
          HotKey = 49220
          Modifiers = [hkCtrl, hkAlt]
          TabOrder = 4
        end
        object MuteKey: THotKey
          Left = 168
          Top = 176
          Width = 145
          Height = 17
          HotKey = 49229
          Modifiers = [hkCtrl, hkAlt]
          TabOrder = 5
        end
      end
    end
    object TabSheet1: TTabSheet
      Caption = 'Language'
      object LanguageGroupBox: TGroupBox
        Left = 20
        Top = 16
        Width = 361
        Height = 89
        Caption = 'Language'
        TabOrder = 0
        object LanguageLabel: TLabel
          Left = 32
          Top = 46
          Width = 143
          Height = 12
          Caption = 'Language of User Interface '
        end
        object LanguageList: TComboBox
          Left = 208
          Top = 43
          Width = 137
          Height = 20
          Style = csDropDownList
          ItemHeight = 12
          ItemIndex = 0
          TabOrder = 0
          Text = 'English'
          Items.Strings = (
            'English'
            'Japanese')
        end
      end
    end
  end
end
