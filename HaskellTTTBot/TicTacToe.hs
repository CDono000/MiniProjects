-- Define Data and Types
data Square = X | O | Empty
    deriving(Eq, Ord)

type Board = [Square]

initBoard :: Board
initBoard = Empty:Empty:Empty:Empty:Empty:Empty:Empty:Empty:Empty:[]

-- Placeing logic
place :: Board -> Square -> Int -> Board
place [] _ _ = []
place (_:sqs) newSq 0 = newSq:sqs
place (sq:sqs) newSq n = sq:(place sqs newSq (n-1))

valid :: Board -> Int -> Bool
valid brd n | 0 <= n && n < (length brd) && (brd !! n) == Empty = True
            | otherwise = False

-- Printing Functions
sqToChar :: Square -> String
sqToChar Empty = " "
sqToChar X = "X"
sqToChar O = "O"

brdToStr :: Board -> String
brdToStr [] = ""
brdToStr (sq:sqs)   | (length sqs) `mod` 3 == 0 = ch ++ "\n---------\n" ++ (brdToStr sqs)
                    | otherwise = ch ++ " | " ++ (brdToStr sqs)
    where
        ch = if sq /= Empty then (sqToChar sq) else (show (9-(length (sq:sqs))))

printBoard :: Board -> IO()
printBoard brd = putStr ("---------\n" ++ brdToStr brd)

-- Checking for a win
checkThree :: Square -> Square -> Square -> Bool
checkThree Empty _ _ = False
checkThree _ Empty _ = False
checkThree _ _ Empty = False
checkThree x y z = (x == y) && (y == z)

checkRows :: Board -> Square
checkRows [] = Empty
checkRows sqs = if check then x else checkRows $ drop 3 sqs
    where
        (x:y:z:[]) = take 3 sqs
        check = checkThree x y z

checkCols :: Board -> Square
checkCols brd
    | length brd < 7 = Empty
    | check = x
    | otherwise = checkCols $ drop 1 brd
    where
        x = brd !! 0
        y = brd !! 3
        z = brd !! 6
        check = checkThree x y z

checkDiag :: Board -> Square
checkDiag (sq1:_:sq3:_:sq5:_:sq7:_:sq9:sqs) | checkThree sq1 sq5 sq9 = sq1
                                            | checkThree sq3 sq5 sq7 = sq3
                                            | otherwise = Empty

winner :: Board -> Square
winner brd  | rowResult /= Empty = rowResult
            | colResult /= Empty = colResult
            | diagResult /= Empty = diagResult
            | otherwise = Empty
    where
        rowResult = checkRows brd
        colResult = checkCols brd
        diagResult = checkDiag brd

-- Checks for Draws
isDraw :: Board -> Bool
isDraw [] = True
isDraw (Empty:_) = False
isDraw (_:sqs) = isDraw sqs

-- Switches the current player
switchPlayer :: Square -> Square
switchPlayer X = O
switchPlayer O = X
switchPlayer _ = Empty

-- Verifies a valid place is entered
whileValid :: Board -> IO Int
whileValid brd = do
                    input <- getLine
                    let place = (read input :: Int)
                    if valid brd place then return place
                    else do
                        putStr ("Please enter a valid place\n")
                        whileValid brd >>= return

playerScore :: Square -> Int
playerScore X = 1
playerScore O = -1
playerScore Empty = 0

count :: Board -> Int
count [] = 0
count (sq:sqs) = (playerScore sq) + count sqs

evaluate :: Board -> Int
evaluate brd = (corners * 50) + (middle * 75) + (edges * 25)
    where
        corners = count ((brd !! 0):(brd !! 2):(brd !! 6):(brd !! 8):[])
        middle = playerScore (brd !! 4)
        edges = count ((brd !! 1):(brd !! 3):(brd !! 5):(brd !! 7):[])

search :: Board -> Square -> (Int, Int)
search brd player   | win == X = (100000 + (evaluate brd), 0)
                    | win == O = (-100000 + (evaluate brd), 0)
                    | isDraw brd = (0, 0)
                    | player == X = maximum moves
                    | otherwise = minimum moves
    where
        win = winner brd
        moves = [(eval, move) | move <- [0..8], valid brd move, 
                let (eval, _) = search (place brd player move) (switchPlayer player)]

twoPlayer :: IO ()
twoPlayer = play initBoard X
    where
        play brd player = do
            printBoard brd
            let win = winner brd
            if win /= Empty then putStr ("Player " ++ (sqToChar win) ++ " wins")
            else if isDraw brd then putStr "Its a Draw"
            else do
                putStr ("Player " ++ (sqToChar player) ++ ", please enter a place\n")
                input <- whileValid brd
                play (place brd player input) (switchPlayer player)

vsBot :: IO ()
vsBot = play initBoard X
    where
        play brd player = do
            let win = winner brd
            if win /= Empty then do
                printBoard brd
                putStr ("Player " ++ (sqToChar win) ++ " wins\n\n")
            else if isDraw brd then do
                printBoard brd
                putStr "Its a Draw"
            else 
                if player == X then do
                    putStr "\n\n"
                    printBoard brd
                    putStr ("Player " ++ (sqToChar player) ++ ", please enter a place\n")
                    input <- whileValid brd
                    play (place brd player input) O
                else do
                    let (_, move) = search brd O
                    play (place brd O move) X