unit Unit1;

interface

uses
Classes, SysUtils, Forms,
Controls, Graphics, Dialogs,
StdCtrls, ExtCtrls, LCLIntf,
LCLType, Menus,
{$ifdef MSWINDOWS or WinCE}Windows,{$endif}
Messages;

type
{$ifdef MSWINDOWS or WinCE}
	TMWndProc = Windows.WNDPROC;
{$endif}

	{ TForm1 }
	TForm1 = class(TForm)
	btnGrab: TButton;
	btnSave: TButton;
	btnQuit: TButton;
  fmt: TComboBox;
  fldrBtn: TButton;
  icons: TImageList;
  Img: TImage;
  isHidden: TCheckBox;
	chkSave: TCheckBox;
  fPath: TEdit;
	getShot: TMenuItem;
	getQuit: TMenuItem;
  Label1: TLabel;
  Label2: TLabel;
  getSel: TMenuItem;
	N1: TMenuItem;
  Panel1: TPanel;
  selDir: TSelectDirectoryDialog;
	showHide: TMenuItem;
	Mnu: TPopupMenu;
	tray: TTrayIcon;
	procedure btnGrabClick(Sender: TObject);
	procedure btnSaveClick(Sender: TObject);
	procedure btnQuitClick(Sender: TObject);
	procedure chkSaveChange(Sender: TObject);
  procedure fldrBtnClick(Sender: TObject);
  procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
	procedure FormCreate(Sender: TObject);
	procedure FormDestroy(Sender: TObject);
	procedure FormWindowStateChange(Sender: TObject);
  procedure getSelClick(Sender: TObject);
	procedure Hook;
	procedure showHideClick(Sender: TObject);
	procedure Unhook;

	public
		isVis: boolean;
    working: boolean;
		shotPath: string;
    fmtPic: integer;
    scr: Graphics.TBitmap;
		procedure CopyScreen(im: TImage);
		procedure ProcessHotKey(SH, HK: LongInt);
  	procedure SaveShot;
    procedure SaveSelShot;
end;

const
  // для удобства  перевода, если  нужно
  // (хотя можно было бы в .inc вынести,
  // но мне было лень :-)
	shotFrmt: array [0..2] of string = ('bmp','png','jpg');
	appStr  = 'ScreenShoter'{$ifdef WinCE}+'CE'{$endif};
	verStr  = 'v1.0.1.0';
	iniStr  = 'ScreenShoter.ini';
	pathStr = 'ShotsPath';
	settStr = 'Settings';
	winxStr = 'XCoord';
	winyStr = 'YCoord';
	winwStr = 'Width';
	winhStr = 'Height';
	picfStr = 'ShotFormat';
	asavStr = 'Autosave';
	hideStr = 'StartHidden';
	hintStr = #13+'ЛКМ - показать/скрыть'+
    				#13+'ПКМ - меню'+
            #13+'PrtScr - скриншот'+
            #13+'Shift+PrtScr - скриншот обасти';
	hsavStr = 'Сохранение скриншота происходит в папку с приложением в вормате JPEG';
	hgrbStr = 'Получить скриншот в окно приложения';
	hchkStr = 'Автоматически сохранять скриншот по нажатию <Скриншот>';
	grabStr = 'Скриншот';
	pgrbStr = 'Скриншот (PrScr)';
  grslStr = 'Скриншот области (Shift+PrScr)';
	saveStr = 'Сохранить';
	chksStr = 'Автосохр.';
	quitStr = 'Выход';
	shhdStr = 'Показать/скрыть';
	lbl1Str = 'Путь сохранения скриншотов:';
	lbl2Str = 'Формат:';
	hiddStr = 'Запускать свёрнутым в трей';

var
	Form1: TForm1;
  {$ifdef MSWINDOWS or WinCE}
	OldProc: TMWndProc;
	function MsgProc(Handle: HWnd; Msg: UInt; WParam: Windows.WParam; LParam: Windows.LParam): LResult; stdcall;
  {$endif}


implementation

{$R *.lfm}

uses IniFiles, Unit2;

{$ifdef MSWINDOWS or WinCE}
function MsgProc(Handle: HWnd; Msg: UInt; WParam: Windows.WParam; LParam: Windows.LParam): LResult; stdcall;
begin
	with Form1 do
	begin
		if Msg = WM_HOTKEY then ProcessHotKey(Wparam,HIWORD(LParam))
		else Result:=Windows.CallWindowProc(OldProc, Handle, Msg, WParam, LParam);
	end;
end;
{$endif}

{ TForm1 }

procedure TForm1.FormCreate(Sender: TObject);
var
	w,h: integer;
	ini: TIniFile;
begin
	{$ifdef WinCE}BorderStyle:=bsSingle;{$endif}

	// Captions //
	Caption:=appStr+' '+verStr;
	tray.Hint:=appStr+' '+verStr+hintStr;
	btnGrab.Caption:=grabStr;
	btnSave.Caption:=saveStr;
	btnQuit.Caption:=quitStr;
	chkSave.Caption:=chksStr;

	btnGrab.Hint:=hgrbStr;
	btnSave.Hint:=hsavStr;
	chkSave.Hint:=hchkStr;

	showHide.Caption:=shhdStr;
	getShot.Caption:=pgrbStr;
  getSel.Caption:=grslStr;
	getQuit.Caption:=quitStr;

	isHidden.Caption:=hiddStr;
	Label1.Caption:=lbl1Str;
	Label2.Caption:=lbl2Str;

	// INI File //
	ini:=TIniFile.Create(ExtractFilePath(Application.ExeName)+iniStr);
	chkSave.Checked:=  ini.ReadBool   (settStr, asavStr, true);
{$ifndef WinCE}
	isHidden.Checked:= ini.ReadBool   (settStr, hideStr, false);
	Width:=            ini.ReadInteger(settStr, winwStr, 280);
	Height:=           ini.ReadInteger(settStr, winhStr, 190);
	Left:=             ini.ReadInteger(settStr, winxStr, (Screen.Width-self.Width)   div 2);
	Top:=              ini.ReadInteger(settStr, winyStr, (Screen.Height-self.Height) div 2);
{$endif}
	fmt.ItemIndex:=    ini.ReadInteger(settStr, picfStr, 2);
	shotPath:=         ini.ReadString(SettStr, pathStr, ExtractFilePath(Application.ExeName));
	ini.Destroy;
	fPath.Caption:=shotPath;
	isVis:=not(isHidden.Checked);
	{$ifdef WinCE}isHidden.Enabled:=false;{$endif}
  working:=False;

	with Img.Canvas do begin
		w:=Width; h:=Height;
		Brush.Color:=0;
		FillRect(0,0,w,h);
	end;
	// PrtScr - скриншот всего экрана;
	// Shift+PrtScr - с выбором области
  // (пока только для Win*-версии,
  // с линупсами придётся повозиться)
  {$ifdef MSWINDOWS or WinCE}
  RegisterHotKey(Handle, 0, 0, VK_SNAPSHOT);
	RegisterHotKey(Handle, 1, MOD_SHIFT, VK_SNAPSHOT);
  {$endif}
	Hook;
	if isHidden.Checked then hide;
end;

procedure TForm1.btnGrabClick(Sender: TObject);
begin
	if isVis then Hide;
  Delay(pause);
	CopyScreen(Img);
	if (not(isVis)) or (chkSave.Checked) then SaveShot;
	if isVis then Show;
end;

procedure TForm1.btnSaveClick(Sender: TObject);
begin
  SaveShot;
end;

procedure TForm1.btnQuitClick(Sender: TObject);
begin
	FormDestroy(Sender);
  Close;
end;

procedure TForm1.chkSaveChange(Sender: TObject);
begin
  btnSave.Enabled:=not(chkSave.Checked);
end;

procedure TForm1.CopyScreen(im: TImage);
var
  ScreenDC: HDC;
begin
  scr:=Graphics.TBitmap.Create;
  ScreenDC:=GetDC(0);
  scr.LoadFromDevice(ScreenDC);
  im.Picture.Bitmap:=scr;
  scr.Free;
end;

procedure TForm1.fldrBtnClick(Sender: TObject);
begin
	selDir.InitialDir:=shotPath;
  if selDir.Execute then begin
		shotPath:=selDir.FileName+PathDelim;
		fPath.Caption:=shotPath;
  end;
end;

procedure TForm1.FormClose(Sender: TObject; var CloseAction: TCloseAction);
var ini: TIniFile;
begin
	ini:=TIniFile.Create(ExtractFilePath(Application.ExeName)+iniStr);
	with ini do begin
		WriteBool   (settStr, hideStr, isHidden.Checked);
		WriteBool   (settStr, asavStr, chkSave.Checked);
		WriteInteger(settStr, winwStr, Width);
		WriteInteger(settStr, winhStr, Height);
		WriteInteger(settStr, winxStr, Left);
		WriteInteger(settStr, winyStr, Top);
		WriteInteger(settStr, picfStr, fmt.ItemIndex);
		ini.WriteString(SettStr, pathStr, shotPath);
		Destroy;
	end;

end;

procedure TForm1.FormDestroy(Sender: TObject);
begin
  Unhook;
  {$ifdef MSWINDOWS or WinCE}
  UnregisterHotKey(Handle, 0);
  {$endif}
end;

procedure TForm1.FormWindowStateChange(Sender: TObject);
begin
	if WindowState=wsMinimized then begin
    isVis:=False;
    WindowState:=wsNormal;
    hide;
  end else isVis:=True;
end;

procedure TForm1.getSelClick(Sender: TObject);
begin
	SaveSelShot;
end;

procedure TForm1.Hook;
begin
  {$ifdef MSWINDOWS or WinCE}
        // WNDPROC = function (_para1:HWND; _para2:UINT; _para3:WPARAM; _para4:LPARAM):LRESULT;stdcall;
//	OldProc:=TMWndProc(Windows.GetWindowLong(Handle, GWL_WNDPROC));
//	Windows.SetWindowLong(Handle, GWL_WNDPROC, LongInt(@MsgProc));
        OldProc := TMWndProc(Windows.GetWindowLongPtr(Handle, GWL_WNDPROC));
        Windows.SetWindowLongPtr(Handle, GWL_WNDPROC, PtrInt(@MsgProc));
{$endif}
end;

procedure TForm1.SaveShot;
var tm, fName: String;
begin
	tm:=FormatDateTime('ddmmyy_HH-MM-SS',Now,[]);
	fName:=tm+'.'+shotFrmt[fmt.ItemIndex];
	Caption:=fName+' - ScreenShoter';
	Img.Picture.SaveToFile(shotPath+fName,shotFrmt[fmt.ItemIndex]);
end;

procedure TForm1.SaveSelShot;
var ScreenForm: TForm2;
begin
  working:=True;
  ScreenForm := TForm2.Create(nil);
  try
    ScreenForm.Width  := Screen.DesktopWidth;
    ScreenForm.Height := Screen.DesktopHeight;
    ScreenForm.Left   := 0;
    ScreenForm.Top    := 0;

    if isVis then self.Hide;
    ScreenForm.ShowModal;
    ShowWindow(Form2.Handle, SW_HIDE);

	finally
		if ScreenForm.isOK=1 then // если не передумали скриншотить область
		begin
			Img.Picture.Assign(scr);
			if chkSave.Checked then SaveShot;
		end;
		ScreenForm.Free;
    if isVis then self.Show;
    working:=False;
	end;
end;

procedure TForm1.showHideClick(Sender: TObject);
begin
	isVis:=not(isVis);
	if isVis then Show else Hide;
  Delay(pause);
end;

procedure TForm1.Unhook;
begin
  {$ifdef MSWINDOWS or WinCE}
	if Assigned(OldProc) then
        begin
           //Windows.SetWindowLong(Handle, GWL_WNDPROC, LongInt(@OldProc));
           Windows.SetWindowLongPtr(Handle, GWL_WNDPROC, PtrInt(@OldProc));
           OldProc:=nil;
        end;
  {$endif}
end;

procedure TForm1.ProcessHotKey(SH,HK: LongInt);
begin
	if SH=0 then
	begin // Без SHIFT'а
		CopyScreen(Img);
		if chkSave.Checked then SaveShot;
	end else if not(working) then // если с SHIFT'ом и еще ничего не выделяем
		SaveSelShot;
end;

end.

