unit Unit2;

interface

uses
	LCLIntf, LCLType,{$ifdef MSWINDOWS or WinCE}Windows,{$endif}
	SysUtils, Variants, Classes, Graphics,
	Controls, Forms, Dialogs, ExtCtrls;

const pause: integer = 100;

procedure Delay(dt: DWord);

type

{ TForm2 }

TForm2 = class(TForm)
{$ifdef WinCE}
buf: TImage;
{$endif}
procedure FormCreate(Sender: TObject);
procedure FormDestroy(Sender: TObject);
procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
procedure FormMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
procedure FormMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
procedure FormMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
procedure FormPaint(Sender: TObject);

private
	isDown, canPaint: Boolean;
	downX, downY, nX, nY: Integer;

public
	isOK: integer;
end;

var
Form2: TForm2;
mx: integer = 0;
my: integer = 0;
mw: integer = 0;
mh: integer = 0;

implementation

{$R *.lfm}

uses Unit1;

function CaptureScreenRect(aRect: TRect): Graphics.TBitmap;
var
	ScreenDC: HDC;
	tmp: Graphics.TBitmap;
  x,y: integer;
  s: string;
begin
	Result:=Graphics.TBitmap.Create;
	tmp:=Graphics.TBitmap.Create;

  with Result, aRect do
	begin
		if (aRect.Right - aRect.Left)>0 then begin
    	Result.Width:=aRect.Right - aRect.Left;
      x:=aRect.Left;
		end else begin
      Result.Width:=aRect.Left - aRect.Right;
      x:=aRect.Right;
		end;
    if (aRect.Bottom - aRect.Top)>0 then begin
    	Result.Height:=aRect.Bottom - aRect.Top;
      y:=aRect.Top;
		end else begin
      Result.Height:= aRect.Top - aRect.Bottom;
      y:=aRect.Bottom;
		end;

    with Form2 do begin
			AlphaBlendValue:=0;
			Visible:=false;
			Hide;
  		Delay(pause);
    end;

    ScreenDC:= GetDC(0);
    tmp.LoadFromDevice(ScreenDC);
    try
//			BitBlt(tmp.Canvas.Handle, 0, 0, Result.Width, Result.Height, ScreenDC,x, y, SRCCOPY);
//      Result.Canvas.CopyRect(aRect,tmp.Canvas,Rect(x,y,Result.Width+x,Result.Height+y));
      Result.Canvas.CopyRect(Rect(0,0,Result.Width,Result.Height),tmp.Canvas,aRect);
		finally
			ReleaseDC(0, ScreenDC);
//			Result.LoadFromDevice(tmp.Canvas.Handle);
		end;
		tmp.Free;
	end;
end;

procedure Delay(dt: DWORD);
var
  tc : DWORD;
begin
  tc := GetTickCount;
  while (GetTickCount < tc + dt) and (not Application.Terminated) do
    Application.ProcessMessages;
end;

{ TForm2 }

procedure TForm2.FormCreate(Sender: TObject);
var n: integer;
begin
  {$ifndef WinCE}
  with Screen do begin
    for n:=0 to MonitorCount-1 do begin
      if Monitors[n].Left<=mx then mx:=Monitors[n].Left;
      if Monitors[n].Top<=my then my:=Monitors[n].Top;
      if Monitors[n].Height>=mh then mh:=Monitors[n].Height;
      mw+=Monitors[n].Width;
    end;
  end;

  self.Left:=mx;
	self.Top:=my;
	self.Width:=mw;
	self.Height:=mh;
  {$endif WinCE}

  {$ifdef WinCE}
  buf:=TImage.Create(self);
  with buf do begin
		Left:=0;
		Top:=0;
		Width:=Screen.Width;
		Height:=Screen.Height;
		//Align:=alClient;
    Parent:=Self;
    OnMouseDown:=FormMouseDown;
    OnMouseMove:=FormMouseMove;
    OnMouseUp:=FormMouseUp;
  end;
  Form1.CopyScreen(buf);
  {$endif}
  isOK:=0;
  nX:=Screen.Width+2;
  nY:=Screen.Height+2;
  AlphaBlendValue:=96;
  canPaint:=true;
end;

procedure TForm2.FormDestroy(Sender: TObject);
begin
  {$ifdef WinCE}
  buf.Free;
  {$endif}
	// Do nothing
end;

procedure TForm2.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var ab: integer;
begin
  ab:=AlphaBlendValue;
	if Key=VK_ESCAPE then Close;
  if (Key=VK_UP) and (ab<255) then inc(ab);
  if (Key=VK_DOWN) and (ab>0) then dec(ab);
  AlphaBlendValue:=ab;
end;

procedure TForm2.FormMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  canPaint:=true;
	isDown:=true;
	downX:=X;
	downY:=Y;
end;

procedure TForm2.FormMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if isDown then begin
    nX:=X; nY:=Y;
  end;
  Invalidate;
end;

procedure TForm2.FormMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  r: TRect;
  nn, mm: integer;
begin
	isDown:=False;
  canPaint:=false;
	if downX<X then r.Left:=downX else r.Left:=X;
	if downY<Y then r.Top:=downY  else r.Top:=Y;
	if X>downX then r.Right:=X    else r.Right:=downX;
	if Y>downY then r.Bottom:=Y   else r.Bottom:=downY;
  AlphaBlendValue:=0;
  Visible:=false;
	hide;
	Delay(pause);
//	ShowMessage('up');
//  Canvas.Clear;
//  Refresh;
//  Invalidate;
//  Repaint;
	Form1.scr:=CaptureScreenRect(r);
	isOK:=1;
  nX:=Screen.Width+2;
  nY:=Screen.Height+2;
	Self.Close;
end;

procedure TForm2.FormPaint(Sender: TObject);
begin
  if (canPaint) then begin
    if (nX<>Screen.Width+2) and (nY<>Screen.Height+2) then
    begin
		  with Canvas do begin
  //      Pen.Color:=clRed;
  //			Pen.Width:=3;

  //			Pen.Style:=psDot;
			  Brush.Color:=clBlack;//clBlue;
  //      Brush.Style:=bsClear;
			  Rectangle(downX, downY, nX, nY);

  //  		Font.Style:=[fsBold];
  //  		Font.Color:=clRed;
  //  		Font.Size:=10;
  //  		TextOut(downX,downY,IntToStr(downX)+' '+IntToStr(downY));
		  end;
    end;
  end else begin
  	Canvas.Clear;
    AlphaBlendValue:=1;
    with Canvas do begin
		  Brush.Color:=clBlack;//clBlue;
      FillRect(0,0,Width,Height);
    end;
    Refresh;
  end;
end;


end.

