module Robot (
    Robot(..)
    ,Direction(..)
    ,Position(..)
    ,Command(..)
    ,move
    ,moveAndRecord
    ,safeMove
    ,testGrid
    ,execute
    -- moveRobot,
    -- robotStatus
) where

import Control.Monad.Writer
import Control.Monad.Reader
import Control.Monad.State

data Direction = North | South | East | West deriving (Show, Eq)

data Position = Position Int Int deriving (Show, Eq)

data Robot = Robot {
    getPosition :: Position,
    getDirection :: Direction
} deriving (Show, Eq)

move :: Robot -> Robot
move (Robot (Position x y) dir) = case dir of
    North -> Robot (Position x (y + 1)) dir
    South -> Robot (Position x (y - 1)) dir
    East  -> Robot (Position (x + 1) y) dir
    West  -> Robot (Position (x - 1) y) dir

-- | moveAndRecord moves the robot and records the action in a Writer monad.
-- It returns the new Robot state along with the log of movements.
-- example usage:
-- ghci> let robot = Robot (Position 0 0) North
-- ghci> let (newRobot, log) = runWriter (moveAndRecord robot)
-- ghci> newRobot
-- Robot (Position 0 1) North
-- ghci> log
-- ["Moved to Position 0 1"]
-- ghci> let (newRobot2, log2) = runWriter (moveAndRecord newRobot)
-- ghci> newRobot2
-- Robot (Position 0 2) North
-- ghci> log2
-- ["Moved to Position 0 2"]  
moveAndRecord :: Robot -> Writer [String] Robot
moveAndRecord robot = do
    let newRobot = move robot
    tell ["Moved to " ++ show (getPosition newRobot)]
    return newRobot

type Grid = [(Position, Bool)] -- Position and whether it's safe

testGrid :: Grid
testGrid = [
    (Position 0 0, True),
    (Position 0 1, True),
    (Position 0 2, False),
    (Position 1 0, True),
    (Position 1 1, True),
    (Position 1 2, True),
    (Position 2 0, False),
    (Position 2 1, True),
    (Position 2 2, True),
    (Position 3 0, True),
    (Position 3 1, False),
    (Position 3 2, True),
    (Position 4 0, True),
    (Position 4 1, True),
    (Position 4 2, True)    
    ]
-- | safeMove checks if the robot can move to a new position safely.
-- It uses the Reader monad to access the grid and determine if the move is safe.
-- If the move is safe, it returns Just newRobot; otherwise, it returns Nothing.
-- example usage:
-- ghci> let robot = Robot (Position 0 0) North
-- ghci> let result = runReader (safeMove robot) testGrid
-- ghci> result
-- Just (Robot (Position 0 1) North)
-- ghci> let unsafeRobot = Robot (Position 0 2) North
-- ghci> let unsafeResult = runReader (safeMove unsafeRobot) testGrid
-- ghci> unsafeResult
-- Nothing
safeMove :: Robot -> Reader Grid (Maybe Robot)
safeMove robot = do
    grid <- ask -- ask fetches the environment (Grid)
    let newRobot = move robot
    if isSafe grid newRobot
        then return (Just newRobot)
        else return Nothing
    where 
        isSafe :: Grid -> Robot -> Bool
        isSafe g (Robot pos _) = case lookup pos g of
            Just True  -> True  -- Position is safe
            _          -> False -- Position is unsafe or not found

-- execute :: Command -> State Robot ()
-- execute Move = do
--     robot <- get -- get the current robot state
--     let newRobot = move robot -- pure function to move the robot
--     put newRobot -- update the state with the new robot

data Command = TurnLeft | TurnRight | Move

-- | execute executes a command on the robot within the State monad.
-- It updates the robot's state based on the command.
-- example usage:
-- ghci> let robot = Robot (Position 0 0) North
-- ghci> let newRobot = execState (execute Move) robot
-- ghci> newRobot
-- Robot (Position 0 1) North
-- ghci> let turnedRobot = execState (execute TurnLeft) robot
-- ghci> turnedRobot
-- Robot (Position 0 0) West
-- ghci> let turnedRightRobot = execState (execute TurnRight) robot
-- ghci> turnedRightRobot
-- Robot (Position 0 0) East
execute :: Command -> State Robot ()
execute Move = do
    robot <- get -- get the current robot state
    let (newRobot, _) = runWriter (moveAndRecord robot) -- move and record the action
    put newRobot -- update the state with the new robot 
execute TurnLeft = do
    robot <- get
    let newDirection = case getDirection robot of
            North -> West
            West  -> South
            South -> East
            East  -> North
    put (robot { getDirection = newDirection }) -- update the direction
execute TurnRight = do
    robot <- get
    let newDirection = case getDirection robot of
            North -> East
            East  -> South
            South -> West
            West  -> North
    put (robot { getDirection = newDirection }) -- update the direction 
