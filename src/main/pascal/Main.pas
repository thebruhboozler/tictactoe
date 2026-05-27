program Tictactoe;

{$mode objfpc}{$H+}

uses
	fpg_base, fpg_main, fpg_form, fpg_button, Ai;

type
	TTicTacToeGame = class(TfpgForm)
	private 
		FBoard: array[0..2, 0..2] of Char;
		FButtons: array[0..2, 0..2] of TfpgButton;
		FClicked: boolean;
		procedure playAnimation();
	public
		procedure AfterCreate; override;
		procedure ButtonClick(Sender: TObject);
	end;

procedure TTicTacToeGame.ButtonClick(Sender: TObject);
var
	btn: TfpgButton;
	i, j: Integer;
begin
	if FClicked then 
		exit;

	if FClicked = false then 
		FClicked := true;

	btn := TfpgButton(Sender);

	i := btn.Tag div 3;
	j := btn.Tag mod 3;

	if FBoard[i, j] = ' ' then
	begin
		FBoard[i, j] := 'x';
		btn.Text := 'x';
	end;
	self.playAnimation;
end;


procedure TTicTacToeGame.playAnimation();
var
	anim: array of integer;
	ai:TAi;
	i,x,y,ind:Integer;
	ch:Char;
begin
	ai:=TAi.Create;
	anim := ai.SolveMinmax(FBoard);
	ch := 'o';

	for i := 0 to High(anim) do 
	begin	
		ind := anim[i];

		x := ind div 3;
		y := ind mod 3;

		FButtons[x,y].Text := ch;	
		
		if ch = 'o' then ch := 'x' else ch := 'o';
	end;
	ai.Free;
end;

procedure TTicTacToeGame.AfterCreate;
var 
i,j:Integer;
btn: TfpgButton; 
cellSize: Integer;
begin
	inherited AfterCreate;
	FClicked := false;
	WindowTitle := 'Tic Tac Toe';
	Width := 300;
	Height := 300;
	
	cellSize := 80;

	for i := 0 to 2 do
		for j := 0 to 2 do
			FBoard[i, j] := ' ';

	for i := 0 to 2 do 
		for j := 0 to 2 do 
		begin 
			btn := TfpgButton.Create(self);
			btn.SetPosition( 20 + (j*cellSize) , 20 + (i*cellSize),cellSize,cellSize);
			btn.Text := '';
			btn.Tag := i * 3 + j;
			btn.OnClick := @ButtonClick;
			FButtons[i , j] := btn;
		end;

end;

procedure MainProc;
var
	game: TTicTacToeGame;
begin
	fpgApplication.Initialize;
	game := TTicTacToeGame.Create(nil);
	try
		game.Show;
		fpgApplication.Run;
	finally
		game.Free;
	end;
end;

begin
	MainProc;
end.
