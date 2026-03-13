unit Unit1;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls;

type
  TForm1 = class(TForm)
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    edtSourceFile: TEdit;
    edtPassword: TEdit;
    edtResult: TEdit;
    btnBrowseSource: TButton;
    btnEncrypt: TButton;
    btnDecrypt: TButton;
    memLog: TMemo;
    OpenDialog1: TOpenDialog;
    SaveDialog1: TSaveDialog;

    procedure btnBrowseSourceClick(Sender: TObject);
    procedure btnEncryptClick(Sender: TObject);
    procedure btnDecryptClick(Sender: TObject);
  private
    procedure Log(const Msg: string);
    function GetGamma(var Y_prev1, Y_prev2: Integer): Byte;
    procedure InitGammaFromPassword(const Password: string; var Key1, Key2: Integer);
    function EncryptFileWithPassword(const InputFile, OutputFile, Password: string): Boolean;
    function DecryptFileWithPassword(const InputFile, OutputFile, Password: string): Boolean;
  public
  end;

const
  M = 4096;
  Y0 = 4003;
  Y1 = 59;
  PASSWORD_MARKER: array[0..7] of Byte = ($AB, $CD, $EF, $12, $34, $56, $78, $90);

var
  Form1: TForm1;

implementation

{$R *.dfm}

procedure TForm1.Log(const Msg: string);
begin
  memLog.Lines.Add(FormatDateTime('[hh:nn:ss] ', Now) + Msg);
end;

function TForm1.GetGamma(var Y_prev1, Y_prev2: Integer): Byte;
var
  Y_new: Integer;
begin
  Y_new := (Y_prev1 + Y_prev2) mod M;
  Result := Y_new mod 256;
  Y_prev2 := Y_prev1;
  Y_prev1 := Y_new;
end;

procedure TForm1.InitGammaFromPassword(const Password: string; var Key1, Key2: Integer);
var
  i: Integer;
  Hash: Integer;
begin
  Hash := 0;
  for i := 1 to Length(Password) do
    Hash := Hash + Ord(Password[i]);

  Key1 := (Y0 + Hash) mod M;
  Key2 := (Y1 + Hash) mod M;

  if Key1 < 0 then Key1 := Key1 + M;
  if Key2 < 0 then Key2 := Key2 + M;
end;

function TForm1.EncryptFileWithPassword(const InputFile, OutputFile, Password: string): Boolean;
var
  FIn, FOut: file;
  InByte, GammaByte: Byte;
  Y1_val, Y2_val: Integer;
  i: Integer;
begin
  Result := False;

  // Проверка пароля
  if Length(Password) < 4 then
  begin
    Log('❌ Пароль должен быть не менее 4 символов!');
    Exit;
  end;

  // Проверка входного файла
  if not FileExists(InputFile) then
  begin
    Log('❌ Файл ' + InputFile + ' не найден!');
    Exit;
  end;

  try
    InitGammaFromPassword(Password, Y1_val, Y2_val);

    AssignFile(FIn, InputFile);
    Reset(FIn, 1);

    AssignFile(FOut, OutputFile);
    Rewrite(FOut, 1);

    try
      // Записываем маркер пароля
      for i := 0 to 7 do
        BlockWrite(FOut, PASSWORD_MARKER[i], 1);

      // Шифруем данные
      while not Eof(FIn) do
      begin
        BlockRead(FIn, InByte, 1);
        GammaByte := GetGamma(Y1_val, Y2_val);
        InByte := InByte xor GammaByte;
        BlockWrite(FOut, InByte, 1);
      end;

      Result := True;
      Log('✅ Файл успешно зашифрован: ' + OutputFile);
    finally
      CloseFile(FOut);
      CloseFile(FIn);
    end;
  except
    on E: Exception do
      Log('❌ Ошибка шифрования: ' + E.Message);
  end;
end;

function TForm1.DecryptFileWithPassword(const InputFile, OutputFile, Password: string): Boolean;
var
  FIn, FOut: file;
  InByte, GammaByte: Byte;
  Y1_val, Y2_val: Integer;
  Marker: array[0..7] of Byte;
  i: Integer;
  MarkerValid: Boolean;
begin
  Result := False;

  // Проверка входного файла
  if not FileExists(InputFile) then
  begin
    Log('❌ Файл ' + InputFile + ' не найден!');
    Exit;
  end;

  try
    AssignFile(FIn, InputFile);
    Reset(FIn, 1);

    try
      // Проверка размера файла
      if FileSize(FIn) < 8 then
      begin
        Log('❌ Файл поврежден или имеет неправильный формат!');
        Exit;
      end;

      // Читаем маркер
      for i := 0 to 7 do
        BlockRead(FIn, Marker[i], 1);

      // Проверяем маркер
      MarkerValid := True;
      for i := 0 to 7 do
      begin
        if Marker[i] <> PASSWORD_MARKER[i] then
        begin
          MarkerValid := False;
          Break;
        end;
      end;

      if not MarkerValid then
      begin
        Log('❌ Неверный пароль или файл поврежден!');
        Exit;
      end;

      // Инициализируем ключи из пароля
      InitGammaFromPassword(Password, Y1_val, Y2_val);

      AssignFile(FOut, OutputFile);
      Rewrite(FOut, 1);

      try
        // Дешифруем данные
        while not Eof(FIn) do
        begin
          BlockRead(FIn, InByte, 1);
          GammaByte := GetGamma(Y1_val, Y2_val);
          InByte := InByte xor GammaByte;
          BlockWrite(FOut, InByte, 1);
        end;

        Result := True;
        Log('✅ Файл успешно расшифрован: ' + OutputFile);
      finally
        CloseFile(FOut);
      end;
    finally
      CloseFile(FIn);
    end;
  except
    on E: Exception do
      Log('❌ Ошибка дешифрования: ' + E.Message);
  end;
end;

procedure TForm1.btnBrowseSourceClick(Sender: TObject);
begin
  if OpenDialog1.Execute then
    edtSourceFile.Text := OpenDialog1.FileName;
end;

procedure TForm1.btnEncryptClick(Sender: TObject);
var
  OutputFile: string;
begin
  // Формируем имя выходного файла
  OutputFile := ExtractFilePath(edtSourceFile.Text) + 'Coded.txt';

  if EncryptFileWithPassword(edtSourceFile.Text, OutputFile, edtPassword.Text) then
  begin
    edtResult.Text := OutputFile;
    Log('🔐 Пароль используется для шифрования');
  end;
end;

procedure TForm1.btnDecryptClick(Sender: TObject);
var
  OutputFile: string;
begin
  // Формируем имя выходного файла
  OutputFile := ExtractFilePath(edtSourceFile.Text) + 'DeCoded.txt';

  if DecryptFileWithPassword(edtSourceFile.Text, OutputFile, edtPassword.Text) then
  begin
    edtResult.Text := OutputFile;
    Log('🔓 Пароль успешно проверен');
  end;
end;

end.
