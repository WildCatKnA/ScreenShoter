program ScreenShoter;

uses
	Interfaces,
  {$ifdef MSWINDOWS or WinCE}Windows,{$endif}
  Forms, Unit1, Unit2;

{$R *.res}

{$ifndef WinCE}
{$ifdef MSWINDOWS}
 var Ex: integer;
{$endif MSWINDOWS}
{$endif WinCE}

begin
	RequireDerivedFormResource:=True;
  Application.Scaled:=True;
	Application.Initialize;

	{$ifndef WinCE}
  {$ifdef MSWINDOWS}
   Ex:=GetWindowLong(FindWindow(nil, appStr), GWL_EXSTYLE);
 	 SetWindowLong(FindWindow(nil, appStr),GWL_EXSTYLE, Ex or WS_EX_TOOLWINDOW and not WS_EX_APPWINDOW);
  {$endif MSWINDOWS}
	{$endif WinCE}

	Application.CreateForm(TForm1, Form1);
	Application.CreateForm(TForm2, Form2);
	{$ifndef WinCE}Application.ShowMainForm:=False;{$endif}
	Application.Run;
end.

