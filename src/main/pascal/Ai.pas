unit Ai;

{$mode objfpc}

interface

type
	TBoard = array[0..2, 0..2] of Char;
	TIntArr = array of Integer;

	TAi = class
	private
		function heuristic(Board: TBoard): Integer;
		function Finished(Board: TBoard): Boolean;
		function normalHelper(Board: TBoard; side: Char; maximizing: Boolean): Integer;
		function reducedHelper(Board: TBoard; side: Char; depth: Integer): Integer;
		function alphaBetaHelper(Board: TBoard; side: Char; depth: Integer): Integer;

		function MinimaxScore(var Board: TBoard; rootSide, currentSide: Char; depth: Integer): Integer;
		function ReducedScore(var Board: TBoard; rootSide, currentSide: Char; remainingDepth: Integer): Integer;
		function AlphaBetaScore(var Board: TBoard; rootSide, currentSide: Char; remainingDepth, alpha, beta: Integer): Integer;
	public
		function SolveMinMax(Board: TBoard): TIntArr;
		function SolveMinMaxReduced(Board: TBoard): TIntArr;
		function SolveMinMaxAlphaBeta(Board: TBoard): TIntArr;
	end;

implementation

function OtherSide(Side: Char): Char;
begin
	if Side = 'x' then
		Result := 'o'
	else
		Result := 'x';
end;

function BoardFull(const Board: TBoard): Boolean;
var
	r, c: Integer;
begin
	for r := 0 to 2 do
		for c := 0 to 2 do
			if Board[r, c] = ' ' then
				Exit(False);

	Result := True;
end;

function CurrentSide(const Board: TBoard): Char;
var
	xCount, oCount: Integer;
	r, c: Integer;
begin
	xCount := 0;
	oCount := 0;

	for r := 0 to 2 do
		for c := 0 to 2 do
		begin
			if Board[r, c] = 'x' then
				Inc(xCount)
			else if Board[r, c] = 'o' then
				Inc(oCount);
		end;

	if xCount <= oCount then
		Result := 'x'
	else
		Result := 'o';
end;

function Winner(const Board: TBoard): Char;
var
	i: Integer;
begin
	for i := 0 to 2 do
	begin
		if (Board[i, 0] = 'x') and (Board[i, 1] = 'x') and (Board[i, 2] = 'x') then Exit('x');
		if (Board[i, 0] = 'o') and (Board[i, 1] = 'o') and (Board[i, 2] = 'o') then Exit('o');

		if (Board[0, i] = 'x') and (Board[1, i] = 'x') and (Board[2, i] = 'x') then Exit('x');
		if (Board[0, i] = 'o') and (Board[1, i] = 'o') and (Board[2, i] = 'o') then Exit('o');
	end;

	if (Board[0, 0] = 'x') and (Board[1, 1] = 'x') and (Board[2, 2] = 'x') then Exit('x');
	if (Board[0, 2] = 'x') and (Board[1, 1] = 'x') and (Board[2, 0] = 'x') then Exit('x');

	if (Board[0, 0] = 'o') and (Board[1, 1] = 'o') and (Board[2, 2] = 'o') then Exit('o');
	if (Board[0, 2] = 'o') and (Board[1, 1] = 'o') and (Board[2, 0] = 'o') then Exit('o');

	Result := ' ';
end;

function LineScore(A, B, C: Char; Side: Char): Integer;
var
	Other: Char;
	SideCount, OtherCount: Integer;
begin
	Other := OtherSide(Side);
	SideCount := 0;
	OtherCount := 0;

	if A = Side then Inc(SideCount) else if A = Other then Inc(OtherCount);
	if B = Side then Inc(SideCount) else if B = Other then Inc(OtherCount);
	if C = Side then Inc(SideCount) else if C = Other then Inc(OtherCount);

	if OtherCount = 0 then
	begin
		case SideCount of
			1: Result := 1;
			2: Result := 5;
			3: Result := 100;
		else
			Result := 0;
		end;
	end
	else if SideCount = 0 then
	begin
		case OtherCount of
			1: Result := -1;
			2: Result := -5;
			3: Result := -100;
		else
			Result := 0;
		end;
	end
	else
		Result := 0;
end;

function EvaluateBoard(const Board: TBoard; Side: Char): Integer;
begin
	Result :=
		LineScore(Board[0, 0], Board[0, 1], Board[0, 2], Side) +
		LineScore(Board[1, 0], Board[1, 1], Board[1, 2], Side) +
		LineScore(Board[2, 0], Board[2, 1], Board[2, 2], Side) +
		LineScore(Board[0, 0], Board[1, 0], Board[2, 0], Side) +
		LineScore(Board[0, 1], Board[1, 1], Board[2, 1], Side) +
		LineScore(Board[0, 2], Board[1, 2], Board[2, 2], Side) +
		LineScore(Board[0, 0], Board[1, 1], Board[2, 2], Side) +
		LineScore(Board[0, 2], Board[1, 1], Board[2, 0], Side);
end;

function TAi.heuristic(Board: TBoard): Integer;
begin
	Result := EvaluateBoard(Board, 'x') - EvaluateBoard(Board, 'o');
end;

function TAi.Finished(Board: TBoard): Boolean;
begin
	Result := (Winner(Board) <> ' ') or BoardFull(Board);
end;

function TAi.MinimaxScore(var Board: TBoard; rootSide, currentSide: Char; depth: Integer): Integer;
var
	r, c, score, best: Integer;
	oppSide: Char;
begin
	oppSide := OtherSide(currentSide);

	if Winner(Board) = rootSide then
		Exit(10 + depth);

	if Winner(Board) = OtherSide(rootSide) then
		Exit(-10 - depth);

	if (depth = 0) or BoardFull(Board) then
		Exit(0);

	if currentSide = rootSide then
	begin
		best := Low(Integer);

		for r := 0 to 2 do
			for c := 0 to 2 do
				if Board[r, c] = ' ' then
				begin
					Board[r, c] := currentSide;
					score := MinimaxScore(Board, rootSide, oppSide, depth - 1);
					Board[r, c] := ' ';

					if score > best then
						best := score;
				end;

		Result := best;
	end
	else
	begin
		best := High(Integer);

		for r := 0 to 2 do
			for c := 0 to 2 do
				if Board[r, c] = ' ' then
				begin
					Board[r, c] := currentSide;
					score := MinimaxScore(Board, rootSide, oppSide, depth - 1);
					Board[r, c] := ' ';

					if score < best then
						best := score;
				end;

		Result := best;
	end;
end;

function TAi.ReducedScore(var Board: TBoard; rootSide, currentSide: Char; remainingDepth: Integer): Integer;
var
	r, c, score, best: Integer;
	oppSide: Char;
begin
	oppSide := OtherSide(currentSide);

	if Winner(Board) = rootSide then
		Exit(10 + remainingDepth);

	if Winner(Board) = OtherSide(rootSide) then
		Exit(-10 - remainingDepth);

	if (remainingDepth = 0) or BoardFull(Board) then
		Exit(EvaluateBoard(Board, rootSide));

	if currentSide = rootSide then
	begin
		best := Low(Integer);

		for r := 0 to 2 do
			for c := 0 to 2 do
				if Board[r, c] = ' ' then
				begin
					Board[r, c] := currentSide;
					score := ReducedScore(Board, rootSide, oppSide, remainingDepth - 1);
					Board[r, c] := ' ';

					if score > best then
						best := score;
				end;

		Result := best;
	end
	else
	begin
		best := High(Integer);

		for r := 0 to 2 do
			for c := 0 to 2 do
				if Board[r, c] = ' ' then
				begin
					Board[r, c] := currentSide;
					score := ReducedScore(Board, rootSide, oppSide, remainingDepth - 1);
					Board[r, c] := ' ';

					if score < best then
						best := score;
				end;

		Result := best;
	end;
end;

function TAi.AlphaBetaScore(var Board: TBoard; rootSide, currentSide: Char; remainingDepth, alpha, beta: Integer): Integer;
var
	r, c, score, best: Integer;
	oppSide: Char;
begin
	oppSide := OtherSide(currentSide);

	if Winner(Board) = rootSide then
		Exit(10 + remainingDepth);

	if Winner(Board) = OtherSide(rootSide) then
		Exit(-10 - remainingDepth);

	if (remainingDepth = 0) or BoardFull(Board) then
		Exit(EvaluateBoard(Board, rootSide));

	if currentSide = rootSide then
	begin
		best := Low(Integer);

		for r := 0 to 2 do
			for c := 0 to 2 do
				if Board[r, c] = ' ' then
				begin
					Board[r, c] := currentSide;
					score := AlphaBetaScore(Board, rootSide, oppSide, remainingDepth - 1, alpha, beta);
					Board[r, c] := ' ';

					if score > best then
						best := score;

					if best > alpha then
						alpha := best;

					if alpha >= beta then
						Exit(best);
				end;

		Result := best;
	end
	else
	begin
		best := High(Integer);

		for r := 0 to 2 do
			for c := 0 to 2 do
				if Board[r, c] = ' ' then
				begin
					Board[r, c] := currentSide;
					score := AlphaBetaScore(Board, rootSide, oppSide, remainingDepth - 1, alpha, beta);
					Board[r, c] := ' ';

					if score < best then
						best := score;

					if best < beta then
						beta := best;

					if alpha >= beta then
						Exit(best);
				end;

		Result := best;
	end;
end;

function TAi.normalHelper(Board: TBoard; side: Char; maximizing: Boolean): Integer;
var
	r, c, score, bestScore, bestMove, emptyCount: Integer;
begin
	emptyCount := 0;

	for r := 0 to 2 do
		for c := 0 to 2 do
			if Board[r, c] = ' ' then
				Inc(emptyCount);

	bestMove := -1;

	if maximizing then
		bestScore := Low(Integer)
	else
		bestScore := High(Integer);

	for r := 0 to 2 do
		for c := 0 to 2 do
			if Board[r, c] = ' ' then
			begin
				Board[r, c] := side;
				score := MinimaxScore(Board, side, OtherSide(side), emptyCount - 1);
				Board[r, c] := ' ';

				if maximizing then
				begin
					if score > bestScore then
					begin
						bestScore := score;
						bestMove := (r * 3) + c;
					end;
				end
				else
				begin
					if score < bestScore then
					begin
						bestScore := score;
						bestMove := (r * 3) + c;
					end;
				end;
			end;

	Result := bestMove;
end;

function TAi.reducedHelper(Board: TBoard; side: Char; depth: Integer): Integer;
var
	r, c, score, bestScore, bestMove: Integer;
begin
	bestMove := -1;
	bestScore := Low(Integer);

	if depth < 0 then
		depth := 0;

	for r := 0 to 2 do
		for c := 0 to 2 do
			if Board[r, c] = ' ' then
			begin
				Board[r, c] := side;
				score := ReducedScore(Board, side, OtherSide(side), depth - 1);
				Board[r, c] := ' ';

				if score > bestScore then
				begin
					bestScore := score;
					bestMove := (r * 3) + c;
				end;
			end;

	Result := bestMove;
end;

function TAi.alphaBetaHelper(Board: TBoard; side: Char; depth: Integer): Integer;
var
	r, c, score, bestScore, bestMove: Integer;
begin
	bestMove := -1;
	bestScore := Low(Integer);

	if depth < 0 then
		depth := 0;

	for r := 0 to 2 do
		for c := 0 to 2 do
			if Board[r, c] = ' ' then
			begin
				Board[r, c] := side;
				score := AlphaBetaScore(Board, side, OtherSide(side), depth - 1, Low(Integer), High(Integer));
				Board[r, c] := ' ';

				if score > bestScore then
				begin
					bestScore := score;
					bestMove := (r * 3) + c;
				end;
			end;

	Result := bestMove;
end;

function TAi.SolveMinMax(Board: TBoard): TIntArr;
var
	side: Char;
	move: Integer;
begin
	SetLength(Result, 0);

	while not Finished(Board) do
	begin
		side := CurrentSide(Board);
		move := normalHelper(Board, side, True);

		if move < 0 then
			Break;

		SetLength(Result, Length(Result) + 1);
		Result[High(Result)] := move;

		Board[move div 3, move mod 3] := side;
	end;
end;

function TAi.SolveMinMaxReduced(Board: TBoard): TIntArr;
var
	side: Char;
	move, depthLeft, i: Integer;
begin
	SetLength(Result, 0);

	while not Finished(Board) do
	begin
		side := CurrentSide(Board);

		depthLeft := 0;
		for i := 0 to 8 do
			if Board[i div 3, i mod 3] = ' ' then
				Inc(depthLeft);

		if depthLeft > 5 then
			depthLeft := 5;

		move := reducedHelper(Board, side, depthLeft);

		if move < 0 then
			Break;

		SetLength(Result, Length(Result) + 1);
		Result[High(Result)] := move;

		Board[move div 3, move mod 3] := side;
	end;
end;

function TAi.SolveMinMaxAlphaBeta(Board: TBoard): TIntArr;
var
	side: Char;
	move, depthLeft, i: Integer;
begin
	SetLength(Result, 0);

	while not Finished(Board) do
	begin
		side := CurrentSide(Board);

		depthLeft := 0;
		for i := 0 to 8 do
			if Board[i div 3, i mod 3] = ' ' then
				Inc(depthLeft);

		move := alphaBetaHelper(Board, side, depthLeft);

		if move < 0 then
			Break;

		SetLength(Result, Length(Result) + 1);
		Result[High(Result)] := move;

		Board[move div 3, move mod 3] := side;
	end;
end;

end.
