object Form1: TForm1
  Left = 0
  Top = 0
  Caption = 'Form1'
  ClientHeight = 440
  ClientWidth = 884
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  Position = poScreenCenter
  PixelsPerInch = 96
  TextHeight = 13
  object Label1: TLabel
    Left = 24
    Top = 67
    Width = 80
    Height = 13
    Caption = #1048#1089#1093#1086#1076#1085#1099#1081' '#1092#1072#1081#1083
  end
  object Label2: TLabel
    Left = 24
    Top = 104
    Width = 37
    Height = 13
    Caption = #1055#1072#1088#1086#1083#1100
  end
  object Label3: TLabel
    Left = 24
    Top = 139
    Width = 53
    Height = 13
    Caption = #1056#1077#1079#1091#1083#1100#1090#1072#1090
  end
  object edtSourceFile: TEdit
    Left = 110
    Top = 64
    Width = 156
    Height = 21
    TabOrder = 0
    Text = 'Source.txt'
  end
  object edtPassword: TEdit
    Left = 110
    Top = 101
    Width = 156
    Height = 21
    PasswordChar = '*'
    TabOrder = 1
  end
  object edtResult: TEdit
    Left = 110
    Top = 136
    Width = 156
    Height = 21
    ReadOnly = True
    TabOrder = 2
    Text = 'DeCoded.txt'
  end
  object btnBrowseSource: TButton
    Left = 296
    Top = 62
    Width = 97
    Height = 25
    Caption = #1054#1073#1079#1086#1088'...'
    TabOrder = 3
    OnClick = btnBrowseSourceClick
  end
  object btnEncrypt: TButton
    Left = 80
    Top = 179
    Width = 97
    Height = 25
    Caption = #1047#1072#1096#1080#1092#1088#1086#1074#1072#1090#1100
    TabOrder = 4
    OnClick = btnEncryptClick
  end
  object btnDecrypt: TButton
    Left = 232
    Top = 179
    Width = 97
    Height = 25
    Caption = #1056#1072#1089#1096#1080#1092#1088#1086#1074#1072#1090#1100
    TabOrder = 5
    OnClick = btnDecryptClick
  end
  object memLog: TMemo
    Left = 24
    Top = 232
    Width = 345
    Height = 169
    Lines.Strings = (
      'memLog')
    ReadOnly = True
    ScrollBars = ssVertical
    TabOrder = 6
  end
  object OpenDialog1: TOpenDialog
    Filter = #1058#1077#1082#1089#1090#1086#1074#1099#1077' '#1092#1072#1081#1083#1099' (*.txt)|*.txt|'#1042#1089#1077' '#1092#1072#1081#1083#1099' (*.*)|*.*'
    Left = 320
    Top = 112
  end
  object SaveDialog1: TSaveDialog
    Filter = #1058#1077#1082#1089#1090#1086#1074#1099#1077' '#1092#1072#1081#1083#1099' (*.txt)|*.txt|'#1042#1089#1077' '#1092#1072#1081#1083#1099' (*.*)|*.*'
    Left = 376
    Top = 112
  end
end
